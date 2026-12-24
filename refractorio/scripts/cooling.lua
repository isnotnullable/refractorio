-- Cold chain: pushes spoil timers back while storage is cold. Never stops them.
local shared = require("shared")
local registry = require("scripts.registry")

local cooling = {}
local PERIOD = 60
local BUCKETS = 6

function cooling.init()
  storage.cooling = storage.cooling or {}
  storage.cooled_bays = storage.cooled_bays or {}
  for bucket = 0, BUCKETS - 1 do storage.cooling[bucket] = storage.cooling[bucket] or registry.new() end
end

local BAY = "ds-cooled-cargo-bay"
local function companion_of(name) return name == BAY and "ds-bay-chiller" or shared.chillers[name] end

function cooling.on_built(entity)
  if not (shared.cooling[entity.name] or entity.name == BAY) then return false end
  local record = {entity = entity}
  local companion = companion_of(entity.name)
  if companion then
    for _, stale in pairs(entity.surface.find_entities_filtered{name = companion, position = entity.position, radius = 0.5}) do stale.destroy() end
    record.chiller = entity.surface.create_entity{name = companion, position = entity.position, force = entity.force}
    record.chiller.destructible = false
    if record.chiller.type == "electric-energy-interface" then record.chiller.energy = 0 end
  end
  if entity.name == BAY then
    storage.cooled_bays[entity.unit_number] = record
    return true
  end
  registry.add(storage.cooling[entity.unit_number % BUCKETS], entity.unit_number, record)
  return true
end

function cooling.on_removed(unit)
  local record = storage.cooled_bays[unit] or registry.remove(storage.cooling[unit % BUCKETS], unit)
  storage.cooled_bays[unit] = nil
  if record and record.chiller and record.chiller.valid then record.chiller.destroy() end
end

-- 0 to 1: how well the storage is being cooled right now.
local function cold_level(record)
  local entity, chiller = record.entity, record.chiller
  if entity.type == "cargo-wagon" then
    local train = entity.train
    if not train then return 0 end
    for _, group in pairs(train.locomotives) do
      for _, locomotive in pairs(group) do
        local burner = locomotive.burner
        if burner then
          if burner.remaining_burning_fuel > 0 or not burner.inventory.is_empty() then return 1 end
        elseif locomotive.energy > 0 then
          return 1
        end
      end
    end
    return 0
  end
  if not (chiller and chiller.valid) then return 0 end
  if chiller.type == "assembling-machine" then
    return chiller.status == defines.entity_status.working and 1 or 0
  end
  return math.min(1, chiller.energy / chiller.electric_buffer_size)
end
cooling.cold_level = cold_level

local function push_back(inventory, amount, now)
  for index = 1, #inventory do
    local stack = inventory[index]
    if stack.valid_for_read then
      local due = stack.spoil_tick
      if due > 0 and not shared.never_cooled[stack.name] then
        -- The engine refuses a timer longer than that of a fresh item.
        local target = math.min(due + amount, now + stack.prototype.get_spoil_ticks(stack.quality))
        if target > due then stack.spoil_tick = target end
      end
    end
  end
end

-- A platform's bays share one inventory, so the effect follows the share of bays that are cooled.
function cooling.cool_platforms(tick)
  local platforms = {}
  for unit, record in pairs(storage.cooled_bays) do
    if not record.entity.valid then
      cooling.on_removed(unit)
    else
      local level, surface = cold_level(record), record.entity.surface
      platforms[surface.index] = platforms[surface.index] or {surface = surface, cold = 0}
      platforms[surface.index].cold = platforms[surface.index].cold + level
      local state = level > 0.95 and "cold" or level > 0.05 and "cooling" or "warm"
      if state ~= record.state then
        record.state = state
        record.entity.custom_status = {diode = defines.entity_status_diode[state == "cold" and "green" or state == "cooling" and "yellow" or "red"], label = {"ds-status." .. state}}
      end
    end
  end
  for _, entry in pairs(platforms) do
    local platform = entry.surface.platform
    local hub = platform and platform.hub
    if hub and hub.valid then
      local bays = entry.surface.count_entities_filtered{type = "cargo-bay"}
      local amount = math.floor(PERIOD * shared.cooled_bay * entry.cold / bays)
      if amount > 0 then push_back(hub.get_inventory(defines.inventory.hub_main), amount, tick) end
    end
  end
end

function cooling.on_tick_slice(tick)
  if tick % PERIOD == 0 then cooling.cool_platforms(tick) end
  local set = storage.cooling[(tick / (PERIOD / BUCKETS)) % BUCKETS]
  for position = #set.list, 1, -1 do
    local record = set.list[position].data
    local entity = record.entity
    if not entity.valid then
      cooling.on_removed(set.list[position].unit)
    else
      local level = cold_level(record)
      -- Whole ticks only. What rounding drops in one round is made up in the next ones.
      local share, round = PERIOD * shared.cooling[entity.name] * level, math.floor(tick / PERIOD)
      local amount = math.floor(share * (round + 1)) - math.floor(share * round)
      if amount > 0 then
        push_back(entity.get_inventory(entity.type == "cargo-wagon" and defines.inventory.cargo_wagon or defines.inventory.chest), amount, tick)
      end
      local state = level > 0.95 and "cold" or level > 0.05 and "cooling" or "warm"
      if state ~= record.state and entity.type ~= "cargo-wagon" then
        record.state = state
        entity.custom_status = {diode = defines.entity_status_diode[state == "cold" and "green" or state == "cooling" and "yellow" or "red"], label = {"ds-status." .. state}}
      end
    end
  end
end

function cooling.names()
  local names = {}
  for name in pairs(shared.cooling) do names[#names + 1] = name end
  names[#names + 1] = BAY
  return names
end

return cooling
