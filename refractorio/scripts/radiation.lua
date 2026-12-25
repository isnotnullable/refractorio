-- Radioactive items harm whoever stands close to them.
local shared = require("shared")
local part = {}
local rules = shared.radiation
local GAUGE = "ds-radiation-gauge"
local STEP, GROUPS = 10, 6 -- every player once a second, not all in the same tick

-- Squared, because sources add up as the root of their sum: a pile shields itself, and it makes no difference how it is divided.
local power = {}
for name, level in pairs(rules.items) do power[name] = rules.levels[level] ^ 2 end

local belts = {["transport-belt"] = true, ["underground-belt"] = true, ["splitter"] = true, ["lane-splitter"] = true, ["loader"] = true, ["loader-1x1"] = true, ["linked-belt"] = true}
-- Reactors, generators and the hub of a platform, which its passengers cannot leave, are not in this list: they are sealed.
local kinds = {"container", "logistic-container", "infinity-container", "linked-container", "temporary-container", "cargo-wagon", "car", "spider-vehicle", "assembling-machine", "furnace", "rocket-silo", "lab",
  "cargo-landing-pad", "cargo-pod", "logistic-robot", "construction-robot", "character", "character-corpse", "item-entity", "inserter"}
for kind in pairs(belts) do kinds[#kinds + 1] = kind end

function part.init()
  if storage.radiation then return end
  storage.radiation = {warned = {}, from = 0}
  if game.tick > 0 and settings.global["ds-radiation"].value then
    storage.radiation.from = game.tick + rules.grace
    game.print({"ds-radiation.new", rules.grace / 3600})
  end
end

local function of_contents(contents)
  local sum = 0
  for _, stack in pairs(contents) do
    local strength = power[stack.name]
    if strength then sum = sum + strength * stack.count end
  end
  return sum
end
local function of_stack(stack)
  local strength = stack and stack.valid_for_read and power[stack.name]
  return strength and strength * stack.count or 0
end

local function of_entity(entity)
  local kind = entity.type
  if belts[kind] then
    local sum = 0
    for index = 1, entity.get_max_transport_line_index() do
      local line = entity.get_transport_line(index)
      if #line > 0 then sum = sum + of_contents(line.get_contents()) end
    end
    return sum
  elseif kind == "item-entity" then return of_stack(entity.stack)
  elseif kind == "inserter" then return of_stack(entity.held_stack)
  end
  local sum = 0
  for index = 1, entity.get_max_inventory_index() do
    local inventory = entity.get_inventory(index)
    if inventory and not inventory.is_empty() then sum = sum + of_contents(inventory.get_contents()) end
  end
  return sum
end

-- Damage a second at the place of a character, before armour.
local function dose_at(character)
  local x, y = character.position.x, character.position.y
  -- What they carry themselves
  local sum = of_entity(character)
  local player = character.player
  if player then sum = sum + of_stack(player.cursor_stack) end
  local vehicle = character.vehicle
  if vehicle and rules.cabins[vehicle.name] then sum = sum + of_entity(vehicle) -- its own trunk is inside
  else
    for _, entity in pairs(character.surface.find_entities_filtered{position = {x, y}, radius = rules.reach + 5, type = kinds}) do
      if entity ~= character and not rules.sealed[entity.name] then
        local box = entity.bounding_box
        local dx = math.max(0, box.left_top.x - x, x - box.right_bottom.x)
        local dy = math.max(0, box.left_top.y - y, y - box.right_bottom.y)
        local distance = math.sqrt(dx * dx + dy * dy)
        if distance < rules.reach then
          local source = of_entity(entity)
          if source > 0 then sum = sum + source * (1 - distance / rules.reach) ^ 4 end
        end
      end
    end
  end
  return math.min(rules.limit, math.sqrt(sum))
end

local function protection(character)
  local armour = character.get_inventory(defines.inventory.character_armor)
  local worn = armour and armour[1]
  local resistance = worn and worn.valid_for_read and (worn.prototype.resistances or {})["ds-radiation"]
  return resistance and resistance.percent or 0
end

-- What a character suffers in one second. Energy shields do not help, so their health is lowered directly.
local function expose(character)
  local harm = dose_at(character) * (1 - protection(character)) - rules.background
  if harm <= 0 then return 0 end
  if character.destructible then
    character.tick_of_last_damage = game.tick -- no healing meanwhile
    if character.health > harm then character.health = character.health - harm
    else
      if character.player then character.player.print({"ds-radiation.killed"}) end
      character.die("neutral")
    end
  end
  return harm
end

local function show(player, harm)
  local gauge = player.gui.top[GAUGE]
  if harm <= 0 then
    if gauge then gauge.destroy() end
    return
  end
  gauge = gauge or player.gui.top.add{type = "label", name = GAUGE, tooltip = {"ds-radiation.help", rules.reach}}
  gauge.caption = {"ds-radiation.gauge", string.format("%.1f", harm)}
  gauge.style.font = "default-large-bold"
  gauge.style.font_color = harm >= 5 and {1, 0.35, 0.25} or {1, 0.85, 0.3}
  if not storage.radiation.warned[player.index] then
    storage.radiation.warned[player.index] = true
    player.print({"ds-radiation.first", rules.reach})
  end
end

local function on_step(event)
  local on = settings.global["ds-radiation"].value and event.tick >= storage.radiation.from
  local group = event.tick / STEP % GROUPS
  for _, player in pairs(game.connected_players) do
    if player.index % GROUPS == group then
      local character = player.character
      show(player, on and character and character.valid and expose(character) or 0)
    end
  end
end

part.show = show
part.ticks = {[STEP] = on_step}
part.events = {[defines.events.on_player_removed] = function(event) storage.radiation.warned[event.player_index] = nil end}
-- Used by the test mod.
part.remote = {radiation_dose = dose_at, radiation_expose = expose, radiation_starts = function() return storage.radiation.from end}

return part
