-- Makes the surface of a dimension: Nauvis's rules with another seed, the tuned ore and the return gate at the arrival place.
local gate = require("shared").gate
local modifiers = require("scripts.gate-modifiers")
local dimensions = {}

local function home_settings()
  local nauvis = game.planets.nauvis
  local wanted = nauvis.prototype.map_gen_settings
  local settings = nauvis.surface and nauvis.surface.map_gen_settings or wanted
  -- A save from before the mod has a Nauvis without the mod's ores.
  for name in pairs(wanted.autoplace_controls or {}) do
    if name:sub(1, 3) == "ds-" and not settings.autoplace_controls[name] then settings.autoplace_controls[name] = {frequency = 1, size = 1, richness = 1} end
  end
  local entities = settings.autoplace_settings.entity
  for name in pairs(wanted.autoplace_settings.entity and wanted.autoplace_settings.entity.settings or {}) do
    if name:sub(1, 3) == "ds-" and entities and not entities.settings[name] then entities.settings[name] = {frequency = 1, size = 1, richness = 1} end
  end
  return settings
end

-- Whether Nauvis has enemies at all.
function dimensions.enemies()
  local settings = home_settings()
  local nests = settings.autoplace_controls["enemy-base"]
  return not settings.no_enemies_mode and not (nests and (nests.size == 0 or nests.frequency == 0))
end

-- A new surface with its modifiers. Its land comes over the next ticks; `furnish` finishes it.
function dimensions.create(name, names, seed)
  local sum, settings = modifiers.sum(names), home_settings()
  settings.seed = seed
  settings.width, settings.height = 2000000, 2000000
  settings.property_expression_names = {}
  for control, value in pairs(settings.autoplace_controls) do
    local prototype = prototypes.autoplace_control[control]
    if prototype and prototype.category == "resource" then value.richness = (value.richness or 1) * sum.ore end
  end
  local nests = settings.autoplace_controls["enemy-base"] or {frequency = 1, size = 1, richness = 1}
  nests.frequency, nests.size = (nests.frequency or 1) * sum.nests[1], (nests.size or 1) * sum.nests[2]
  settings.autoplace_controls["enemy-base"] = nests

  local surface = game.create_surface(name, settings)
  surface.set_property("ds-sky", 0)
  surface.solar_power_multiplier = sum.solar
  if sum.day then surface.daytime_parameters = sum.day end
  if next(sum.effect) then surface.global_effect = sum.effect end
  game.forces.enemy.set_evolution_factor(sum.evolution, surface)
  surface.request_to_generate_chunks({0, 0}, gate.chunks)
  return surface
end

function dimensions.has_land(surface)
  for x = -gate.chunks, gate.chunks do for y = -gate.chunks, gate.chunks do
    if not surface.is_chunk_generated({x, y}) then return false end
  end end
  return true
end

local function place_ore(surface, element, amount)
  local name, centre, radius = gate.ores[element], gate.ore_centre, gate.ore_radius
  for _, entity in pairs(surface.find_entities_filtered{position = centre, radius = radius + 1, type = {"resource", "tree", "simple-entity", "cliff"}}) do entity.destroy() end
  local spots, share = {}, 0
  for x = -radius, radius do for y = -radius, radius do
    local depth = 1 - math.sqrt(x * x + y * y) / radius
    if depth > 0 then
      spots[#spots + 1] = {{centre[1] + x + 0.5, centre[2] + y + 0.5}, 0.3 + depth}
      share = share + 0.3 + depth
    end
  end end
  for _, spot in pairs(spots) do
    surface.create_entity{name = name, position = spot[1], amount = math.max(1, math.floor(amount * spot[2] / share)), enable_tree_removal = false, snap_to_tile_center = true}
  end
end

-- Solid ground, the ore and the return gate, which is returned.
function dimensions.furnish(surface, force, element, names)
  local sum, radius = modifiers.sum(names), gate.ground_radius
  local tiles = {}
  for _, tile in pairs(surface.find_tiles_filtered{position = {0, 0}, radius = radius, collision_mask = "water_tile"}) do
    tiles[#tiles + 1] = {name = "dirt-3", position = tile.position}
  end
  if #tiles > 0 then surface.set_tiles(tiles) end
  for _, entity in pairs(surface.find_entities_filtered{position = {0, 0}, radius = radius, force = "enemy"}) do entity.destroy() end
  for _, entity in pairs(surface.find_entities_filtered{area = {{-12, -12}, {12, 12}}, type = {"resource", "tree", "simple-entity", "cliff"}}) do entity.destroy() end
  place_ore(surface, element, gate.ore_amount * sum.element)
  local arrival = surface.create_entity{name = "ds-return-gate", position = {0, 0}, force = force}
  arrival.destructible = false
  force.set_spawn_position({0, 9}, surface)
  force.chart(surface, {{-96, -96}, {96, 96}})
  return arrival
end

return dimensions
