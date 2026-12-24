-- The shattered planet: permanent night, and debris that falls on buildings.
local shared = require("shared")
local registry = require("scripts.registry")
local part = {}
local PLANET, debris = shared.shattered.planet, shared.debris

-- The planet does not turn, and its sun is another star's.
local function darken(surface)
  surface.always_day = false
  surface.freeze_daytime = true
  surface.daytime = 0.5
end

local function the_surface()
  local planet = game.planets[PLANET]
  return planet and planet.surface
end

local function landed(surface)
  local state = storage.shattered
  if state.landed or not surface or surface ~= the_surface() then return end
  state.landed = game.tick
  state.next = game.tick + debris.quiet
end

function part.init()
  storage.shattered = storage.shattered or {strikes = 0, stopped = 0, shields = registry.new()}
  local surface = the_surface()
  if surface then darken(surface) end
end

function part.names() return {"ds-debris-shield"} end
function part.on_built(entity)
  if entity.name ~= "ds-debris-shield" then return false end
  registry.add(storage.shattered.shields, entity.unit_number, entity)
  return true
end
function part.on_removed(unit) registry.remove(storage.shattered.shields, unit) end

-- A shield counts only with at least half of the power it wants.
local function up(shield) return not shield.disabled_by_script and not shield.frozen and shield.energy >= shield.electric_buffer_size * 0.5 end

-- To the game it is a beacon without modules, so its status is written here. The status of a stopped one belongs to stops.lua.
local function show(unit, shield)
  if not shield.valid then registry.remove(storage.shattered.shields, unit) return end
  if shield.disabled_by_script then return end
  local status = nil
  if up(shield) then status = {diode = defines.entity_status_diode.green, label = {"ds-status.shield-up"}} end
  shield.custom_status = status
end

local function shielded(surface, position)
  local range = debris.shield_range
  local area = {{position.x - range, position.y - range}, {position.x + range, position.y + range}}
  for _, shield in pairs(surface.find_entities_filtered{name = "ds-debris-shield", area = area}) do
    local at = shield.position
    if math.abs(at.x - position.x) <= range and math.abs(at.y - position.y) <= range and up(shield) then return shield end
  end
end

local not_buildings = {character = true, ["entity-ghost"] = true, ["tile-ghost"] = true, ["cargo-pod"] = true, ["construction-robot"] = true, ["logistic-robot"] = true}

-- Any chunk with buildings is as likely as another, so a compact base is hit less often than its size suggests.
local function pick(surface)
  local forces = {}
  for _, force in pairs(game.forces) do
    if force.name ~= "enemy" and force.name ~= "neutral" then forces[#forces + 1] = force end
  end
  for _ = 1, 30 do
    local chunk = surface.get_random_chunk()
    local filter = {force = forces, area = {{chunk.x * 32, chunk.y * 32}, {chunk.x * 32 + 32, chunk.y * 32 + 32}}}
    local found = surface.find_entities_filtered(filter)
    for index = #found, 1, -1 do
      if not found[index].destructible or not_buildings[found[index].type] then table.remove(found, index) end
    end
    if #found > 0 then return found[math.random(#found)] end
  end
end

function part.strike(surface)
  local building = pick(surface)
  if not building then return false end
  local state, spread = storage.shattered, debris.spread
  local target = {x = building.position.x + (math.random() * 2 - 1) * spread, y = building.position.y + (math.random() * 2 - 1) * spread}
  local from = {x = target.x + 15, y = target.y - 26}
  if shielded(surface, target) then
    state.stopped = state.stopped + 1
    surface.create_entity{name = "ds-stopped-debris", position = from, target = {target.x + 5, target.y - 9}, speed = 0.5, force = "enemy"}
  else
    state.strikes = state.strikes + 1
    surface.create_entity{name = "ds-falling-debris", position = from, target = target, speed = 0.5, force = "enemy"}
    for _, player in pairs(building.force.connected_players) do
      player.add_custom_alert(building, {type = "item", name = "ds-nickel-iron"}, {"ds-message.debris"}, true)
    end
  end
  return true
end

part.ticks =
{
  [60] = function(event)
    local state = storage.shattered
    registry.walk(state.shields, 5, show)
    if not state.landed then
      if event.tick % 600 == 0 then for _, player in pairs(game.connected_players) do landed(player.physical_surface) end end
      return
    end
    if event.tick < state.next then return end
    local surface = the_surface()
    if not surface or not settings.global["ds-debris"].value then state.next = event.tick + 600 return end
    if part.strike(surface) then
      state.next = event.tick + math.random(debris.every[1], debris.every[2])
    else
      state.next = event.tick + 60 -- no buildings met in thirty random places
    end
  end
}

part.events =
{
  [defines.events.on_surface_created] = function(event)
    local surface = game.surfaces[event.surface_index]
    if surface and surface == the_surface() then darken(surface) end
  end,
  [defines.events.on_cargo_pod_finished_descending] = function(event)
    if event.cargo_pod and event.cargo_pod.valid then landed(event.cargo_pod.surface) end
  end,
  [defines.events.on_player_changed_surface] = function(event) landed(game.get_player(event.player_index).physical_surface) end
}

-- For the tests: read the state, and move the hour of quiet.
part.remote =
{
  shattered_state = function() return storage.shattered end,
  shattered_landed_since = function(ticks)
    storage.shattered.landed = game.tick - ticks
    storage.shattered.next = storage.shattered.landed + debris.quiet
  end,
  shattered_strike = function() return part.strike(the_surface()) end,
  shattered_debris = function(on) settings.global["ds-debris"] = {value = on} end
}

return part
