-- Space platform temperature: freezing away from the sun, overheating close to it.
local shared = require("shared")
local stops = require("scripts.stops")

local thermal = {}
local PERIOD = 120
local FREEZE_BELOW = -10
local HOT_ABOVE = 70
local PIPE_MINIMUM = 30
local ONE_IN = shared.slowed_one_in
local freezable_types = {"assembling-machine", "furnace", "lab", "inserter", "asteroid-collector"}
local overheat_types = {["assembling-machine"] = true, furnace = true, lab = true}

-- Equilibrium temperature in degrees Celsius for a given solar power in percent.
local curve = {{0, -220}, {20, -180}, {60, -130}, {120, -60}, {200, 0}, {300, 20}, {600, 140}, {1200, 300}}
-- Places without a solar value of their own.
local dark_places = {["solar-system-edge"] = 20, ["shattered-planet"] = 5}

function thermal.init() storage.thermal = storage.thermal or {} end

local function solar_at(location)
  return dark_places[location.name] or location.solar_power_in_space
end

function thermal.solar(platform)
  if platform.space_location then return solar_at(platform.space_location) end
  local connection = platform.space_connection
  if not connection then return 300 end
  local from, to = solar_at(connection.from), solar_at(connection.to)
  return from + (to - from) * (platform.distance or 0)
end

function thermal.equilibrium(solar)
  for index = 2, #curve do
    local low, high = curve[index - 1], curve[index]
    if solar <= high[1] then return low[2] + (high[2] - low[2]) * (solar - low[1]) / (high[1] - low[1]) end
  end
  return curve[#curve][2]
end

local function hot_pipes(surface)
  local map = {}
  for _, source in pairs(surface.find_entities_filtered{type = {"heat-pipe", "reactor"}}) do
    if source.temperature > PIPE_MINIMUM then
      local box = source.bounding_box
      for x = math.floor(box.left_top.x + 0.05), math.floor(box.right_bottom.x - 0.05) do
        for y = math.floor(box.left_top.y + 0.05), math.floor(box.right_bottom.y - 0.05) do
          map[x .. ":" .. y] = source
        end
      end
    end
  end
  return map
end

-- An insulated pipe is the first choice when several kinds touch the machine.
local function beside_heat(entity, map)
  local box, plain = entity.bounding_box, nil
  for x = math.floor(box.left_top.x + 0.05) - 1, math.floor(box.right_bottom.x - 0.05) + 1 do
    for y = math.floor(box.left_top.y + 0.05) - 1, math.floor(box.right_bottom.y - 0.05) + 1 do
      local source = map[x .. ":" .. y]
      if source and source.temperature > PIPE_MINIMUM then
        if shared.insulated[source.name] then return source end
        plain = plain or source
      end
    end
  end
  return plain
end

local radiator_names = {}
for name in pairs(shared.radiators) do radiator_names[#radiator_names + 1] = name end
table.sort(radiator_names)

-- Tiles that all radiators on a platform cover. Quality adds what it adds to most machines: 30% for each step.
local function radiator_cover(surface)
  local covered = 0
  for _, radiator in pairs(surface.find_entities_filtered{name = radiator_names}) do
    covered = covered + shared.radiators[radiator.name] * radiator.quality.default_multiplier
  end
  return covered
end

function thermal.update_platform(platform)
  local surface, hub = platform.surface, platform.hub
  if not (surface and hub and hub.valid) then return end
  local state = storage.thermal[platform.index]
  if not state then state = {temperature = 20} storage.thermal[platform.index] = state end

  local ambient = thermal.equilibrium(thermal.solar(platform))
  if ambient > 40 then
    local tiles = surface.count_tiles_filtered{name = "space-platform-foundation"}
    local covered = radiator_cover(surface)
    ambient = 40 + (ambient - 40) * (1 - math.min(1, covered / math.max(1, tiles)))
    state.bare_tiles = math.max(0, math.ceil(tiles - covered))
  else
    state.bare_tiles = nil
  end
  -- Drift towards equilibrium with a time constant of one minute.
  state.temperature = state.temperature + (ambient - state.temperature) * (1 - math.exp(-PERIOD / 3600))

  local freezing, hot = state.temperature < FREEZE_BELOW, state.temperature > HOT_ABOVE
  if freezing or hot or state.affected then
    local pipes = freezing and hot_pipes(surface) or nil
    local period = math.floor(game.tick / PERIOD)
    local severity = math.max(0.5, math.min(3, -state.temperature / 60))
    for _, machine in pairs(surface.find_entities_filtered{type = freezable_types}) do
      if hot then
        if overheat_types[machine.type] then stops.slow(machine, "hot", (period + machine.unit_number) % ONE_IN == 0, {"ds-status.overheated"}, "utility/warning_icon") end
      elseif freezing then
        local source = beside_heat(machine, pipes)
        if source then
          -- Heat is taken from the pipe: a machine's normal heating demand, scaled by how cold space is here.
          local demand = machine.prototype.heating_energy
          if demand <= 0 then demand = 100000 / 60 end
          demand = demand * (shared.insulated[source.name] or 1)
          local capacity = source.prototype.heat_buffer_prototype.specific_heat
          source.temperature = math.max(15, source.temperature - demand * PERIOD * severity / capacity)
          stops.resume(machine, "hot", "frozen")
        else
          stops.slow(machine, "frozen", (period + machine.unit_number) % ONE_IN == 0, {"ds-status.frozen"}, "utility/frozen_icon")
        end
      else
        stops.resume(machine, "hot", "frozen")
      end
    end
    state.affected = freezing or hot
  end

  local degrees = string.format("%.0f", state.temperature)
  local diode = (freezing or hot) and "red" or "green"
  local label = {"ds-status.platform-temperature", degrees}
  if hot or (state.bare_tiles and ambient > HOT_ABOVE) then label = {"ds-status.platform-hot", degrees, state.bare_tiles or 0}
  elseif freezing then label = {"ds-status.platform-freezing", degrees} end
  hub.custom_status = {diode = defines.entity_status_diode[diode], label = label}
end

function thermal.on_tick_slice(tick)
  if not settings.global["ds-space-temperature"].value then return end
  local slice = (tick / 10) % (PERIOD / 10)
  for _, force in pairs(game.forces) do
    for _, platform in pairs(force.platforms) do
      if platform.valid and platform.index % (PERIOD / 10) == slice then thermal.update_platform(platform) end
    end
  end
end

function thermal.release_all()
  for _, force in pairs(game.forces) do
    for _, platform in pairs(force.platforms) do
      if platform.valid and platform.surface then
        for _, machine in pairs(platform.surface.find_entities_filtered{type = freezable_types}) do stops.resume(machine, "hot", "frozen") end
        if platform.hub then platform.hub.custom_status = nil end
      end
    end
  end
  storage.thermal = {}
end

return thermal
