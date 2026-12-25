-- The shattered planet as a place to land: ground, resources, debris, and what is made there.
local u = require("prototypes.util")
local shared = require("shared")
local I, F, recipe, badge = u.I, u.F, u.recipe, u.badge
local spec, debris = shared.shattered, shared.debris
local base = "__base__/graphics/technology/"
local space = "__space-age__/graphics/technology/"

------------------------------------------------------------------ orbits
-- What a location throws at parked ships also reaches along its routes, fading towards the other end. Both orbits get
-- calmer below, so their share is written into the routes first, and flights meet exactly what they met before.
local locations = {[spec.planet] = data.raw["space-location"][spec.planet], ["solar-system-edge"] = data.raw["space-location"]["solar-system-edge"]}
for _, connection in pairs(data.raw["space-connection"]) do
  for _, side in pairs({"from", "to"}) do
    local location = locations[connection[side]]
    local reach = location and location.asteroid_spawn_influence or 0
    if location and reach > 0 then
      connection.asteroid_spawn_definitions = connection.asteroid_spawn_definitions or {}
      for _, spawn in pairs(location.asteroid_spawn_definitions or {}) do
        local function point(distance, probability)
          return {distance = side == "from" and distance or 1 - distance, probability = probability, speed = spawn.speed, angle_when_stopped = spawn.angle_when_stopped}
        end
        local points = {point(0, spawn.probability), point(reach, 0)}
        if reach < 1 then points[3] = point(1, 0) end
        table.sort(points, function(a, b) return a.distance < b.distance end)
        table.insert(connection.asteroid_spawn_definitions, {type = spawn.type, asteroid = spawn.asteroid, spawn_points = points})
      end
    end
  end
end
local aquilo = data.raw.planet.aquilo
for _, location in pairs(locations) do
  location.asteroid_spawn_influence = 0.0001
  location.asteroid_spawn_definitions = table.deepcopy(aquilo.asteroid_spawn_definitions)
  for _, spawn in pairs(location.asteroid_spawn_definitions) do
    if spawn.type ~= "asteroid-chunk" then spawn.probability = spawn.probability * spec.orbit_share end
  end
end

------------------------------------------------------------------ the planet
local planet = locations[spec.planet]
data.raw["space-location"][spec.planet] = nil
planet.type = "planet"
-- Kept from the passing point: fly_condition, so that ships collecting promethium can still turn around on the way.
planet.platform_procession_set = table.deepcopy(aquilo.platform_procession_set)
planet.planet_procession_set = table.deepcopy(aquilo.planet_procession_set)
planet.procession_graphic_catalogue = table.deepcopy(aquilo.procession_graphic_catalogue)
planet.entities_require_heating = true
planet.surface_properties = {["day-night-cycle"] = 0, ["magnetic-field"] = 5, ["solar-power"] = 1, pressure = spec.pressure, gravity = 2, ["robot-energy-usage"] = 5}
data:extend({planet})

------------------------------------------------------------------ ground
local function tile(source, name, tint, map_color, probability)
  local prototype = table.deepcopy(data.raw.tile[source])
  prototype.name = name
  prototype.tint = tint
  prototype.map_color = map_color
  prototype.autoplace = {probability_expression = probability}
  data:extend({prototype})
  return prototype
end
tile("dust-flat", "ds-crust", {0.62, 0.62, 0.70}, {0.25, 0.25, 0.30}, "10 * (ds_shattered_ground > 0)")
tile("dust-lumpy", "ds-crust-rough", {0.46, 0.44, 0.50}, {0.19, 0.18, 0.22}, "11 * (ds_shattered_ground > 0) * (ds_shattered_rough > 0.35)")
tile("empty-space", "ds-crust-gap", nil, {0, 0, 0}, "5").default_cover_tile = "foundation"
table.insert(data.raw.item.foundation.place_as_tile.tile_condition, "ds-crust-gap")

-- First patches stand in a ring around the landing place, 72 degrees apart. Every patch carries its own ground.
local settings, controls = {}, {}
local resources =
{
  {name = "nickel-iron",  tint = {0.78, 0.72, 0.68}, map = {0.62, 0.54, 0.48}, start = 1500, far = 3000},
  {name = "olivine",      tint = {0.62, 0.86, 0.42}, map = {0.42, 0.70, 0.26}, start = 1000, far = 2000},
  {name = "platinum-ore", tint = {0.90, 0.94, 1.00}, map = {0.84, 0.88, 1.00}, start = 500,  far = 1000},
  {name = "icy-crust",    tint = {0.62, 0.84, 1.00}, map = {0.50, 0.76, 0.96}, start = 2000, far = 4000},
  {name = "core-vent",    tint = {1.00, 0.52, 0.30}, map = {1.00, 0.36, 0.14}, start = 1200000, far = 1500000}
}
local starts, spots = {}, {}
for index, ore in ipairs(resources) do
  local name, key = "ds-" .. ore.name, "ds_shattered_" .. ore.name:gsub("-", "_")
  local vent = ore.name == "core-vent"
  local dial = "control:" .. name
  local entity = table.deepcopy(data.raw.resource[vent and "crude-oil" or "iron-ore"])
  entity.name = name
  entity.order = "a-b-w-" .. index
  entity.map_color = ore.map
  entity.factoriopedia_simulation = nil
  u.tint(entity.stages, ore.tint)
  if vent then
    entity.icons, entity.icon = {{icon = entity.icon, tint = ore.tint}}, nil
    entity.category = "ds-core-vent"
    entity.minable.results = {{type = "fluid", name = "steam", amount = 10, temperature = 500}}
    entity.infinite_depletion_amount = 0 -- the core will not cool in a player's lifetime
    entity.stateless_visualisation = nil
    entity.created_effect = nil
  else
    entity.icon = u.icons .. ore.name .. ".png"
    entity.minable.result = name
    entity.mining_visualisation_tint = ore.tint
  end
  local start, spot = key .. "_start", key .. "_spots"
  starts[#starts + 1], spots[#spots + 1] = start, spot
  local amount = "max((" .. start .. " > 0) * " .. ore.start .. ", (" .. spot .. " > 0) * " .. ore.far .. " * (1 + distance / 1000))"
  entity.autoplace =
  {
    control = name, order = vent and "c" or "b",
    probability_expression = "(var('" .. dial .. ":size') > 0) * " .. (vent and ("max(" .. start .. " * 0.05, min(1, " .. spot .. ") * 0.03)") or ("(max(" .. start .. ", " .. spot .. ") > 0)")),
    richness_expression = amount .. " * random_penalty_between(0.8, 1.2, 1) * var('" .. dial .. ":richness')"
  }
  data:extend(
  {
    entity,
    {type = "autoplace-control", name = name, localised_name = {"", "[entity=" .. name .. "] ", {"entity-name." .. name}}, richness = true, order = "w-" .. index, category = "resource"},
    {
      type = "noise-expression", name = start,
      expression = "starting_spot_at_angle{angle = map_seed_normalized * 3600 + " .. (index * 72) .. ", distance = " .. spec.patch_distance .. ", radius = "
        .. spec.patch_radius .. " * sqrt(var('" .. dial .. ":size')) + 0.001, x_distortion = ds_shattered_wobble * 6, y_distortion = ds_shattered_wobble * -5}"
    },
    {
      type = "noise-expression", name = spot,
      expression = "min((distance - 130) / 40, ds_shattered_spot{index = " .. (index - 1) .. ", region = 180 + 120 / var('" .. dial .. ":frequency'), radius = 20 * sqrt(var('" .. dial .. ":size')) + 0.001}) + 0.15 * ds_shattered_wobble"
    }
  })
  controls[name], settings[name] = {}, {}
end
data:extend(
{
  {type = "resource-category", name = "ds-core-vent"},
  {
    -- One patch of each resource in every region.
    type = "noise-function", name = "ds_shattered_spot", parameters = {"index", "region", "radius"},
    expression = "spot_noise{x = x, y = y, seed0 = map_seed, seed1 = 7741, candidate_spot_count = 1, suggested_minimum_candidate_point_spacing = 90, skip_span = 5, skip_offset = index,\z
      region_size = region, density_expression = 1, spot_quantity_expression = radius * radius, spot_radius_expression = radius, hard_region_target_quantity = 0,\z
      spot_favorability_expression = 1, basement_value = -1, maximum_spot_basement_radius = radius * 2}"
  },
  {type = "noise-expression", name = "ds_shattered_wobble", expression = "multioctave_noise{x = x, y = y, persistence = 0.6, seed0 = map_seed, seed1 = 5511, octaves = 3, input_scale = 1/12, output_scale = 0.7}"},
  {type = "noise-expression", name = "ds_shattered_rough", expression = "multioctave_noise{x = x, y = y, persistence = 0.7, seed0 = map_seed, seed1 = 3307, octaves = 4, input_scale = 1/16, output_scale = 1}"},
  {
    type = "noise-expression", name = "ds_shattered_ground",
    expression = "max(" .. spec.ground .. " - distance + 6 * ds_shattered_wobble * (distance > 70), " .. table.concat(starts, " + 0.4, ") .. " + 0.4, " .. table.concat(spots, " + 0.6, ")
      .. " + 0.6, multioctave_noise{x = x, y = y, persistence = 0.6, seed0 = map_seed, seed1 = 991, octaves = 4, input_scale = 1/40, output_scale = 40} + 5)"
  }
})
planet.map_gen_settings =
{
  property_expression_names = {},
  autoplace_controls = controls,
  autoplace_settings =
  {
    tile = {settings = {["ds-crust"] = {}, ["ds-crust-rough"] = {}, ["ds-crust-gap"] = {}}},
    entity = {settings = settings},
    decorative = {settings = {}}
  }
}

------------------------------------------------------------------ debris
local rock = "__space-age__/graphics/icons/metallic-asteroid-chunk.png"
local function projectile(name, effects)
  data:extend(
  {
    {
      type = "projectile", name = name, flags = {"not-on-map"}, hidden = true, icon = rock,
      acceleration = 0, direction_only = false, collision_box = {{0, 0}, {0, 0}},
      animation = {filename = rock, size = 64, scale = 0.9, frame_count = 1},
      light = {intensity = 0.6, size = 10, color = {1, 0.7, 0.4}},
      action = {type = "direct", action_delivery = {type = "instant", target_effects = effects}}
    }
  })
end
projectile("ds-falling-debris",
{
  {type = "create-entity", entity_name = "medium-explosion"},
  {
    type = "nested-result",
    action = {type = "area", radius = debris.radius, action_delivery = {type = "instant", target_effects = {{type = "damage", damage = {amount = debris.damage, type = "physical"}}}}}
  }
})
projectile("ds-stopped-debris", {{type = "create-entity", entity_name = "explosion"}})

------------------------------------------------------------------ buildings
local here = {{property = "pressure", min = spec.pressure, max = spec.pressure}}
local function field(entity, key, value) entity.custom_tooltip_fields = {{name = {"ds-tooltip." .. key}, value = value}} end

-- The shield is a beacon without modules, because a beacon shows its range when it is placed.
local shield_tint = {0.45, 0.70, 1.00}
local shield = u.copy_entity("beacon", "beacon", "ds-debris-shield", shield_tint, {"graphics_set"})
shield.supply_area_distance = debris.shield_range - 1 -- counted from the edge of the building
shield.quality_affects_supply_area_distance = false
shield.module_slots, shield.quality_affects_module_slots = 0, false
shield.allowed_effects = {}
shield.energy_usage = "10MW"
shield.max_health = 1000
field(shield, "shield-range", {"ds-tooltip.tiles", tostring(debris.shield_range)})

local vent_tint = {1.00, 0.62, 0.42}
local tap = u.copy_entity("mining-drill", "pumpjack", "ds-core-tap", vent_tint, {"graphics_set", "base_picture"})
tap.resource_categories = {"ds-core-vent"}
tap.heating_energy = nil -- it stands on a hot vent

local heater_tint = {0.75, 0.85, 1.00}
local heater = u.copy_entity("reactor", "heating-tower", "ds-core-heater", heater_tint, {"picture"})
heater.consumption = "10MW"
heater.energy_source =
{
  type = "fluid", burns_fluid = false, scale_fluid_usage = true, destroy_non_fuel_fluid = false, effectivity = 1, maximum_temperature = 500,
  fluid_box =
  {
    volume = 200, filter = "steam", production_type = "input", pipe_covers = table.deepcopy(data.raw.generator["steam-turbine"].fluid_box.pipe_covers),
    pipe_connections =
    {
      {flow_direction = "input-output", direction = defines.direction.north, position = {1, -1}},
      {flow_direction = "input-output", direction = defines.direction.south, position = {-1, 1}}
    }
  }
}
heater.heat_buffer.max_temperature = 500
heater.surface_conditions = nil

local alloy_tint = {0.82, 0.66, 1.00}
local drill = u.copy_entity("mining-drill", "big-mining-drill", "ds-core-drill", alloy_tint, {"graphics_set", "wet_mining_graphics_set"})
drill.mining_speed = 7.5
drill.resource_searching_radius = 9.49
drill.resource_drain_rate_percent = 25
drill.energy_usage = "1500kW"
drill.max_health = 600
drill.surface_conditions = here

local turbine = u.copy_entity("generator", "steam-turbine", "ds-superalloy-turbine", alloy_tint, {"pictures"})
turbine.fluid_usage_per_tick = 3
turbine.fluid_box.volume = 600
turbine.max_health = 600

data:extend(
{
  shield, tap, heater, drill, turbine,
  u.copy_item("beacon", "ds-debris-shield", shield_tint, {subgroup = "defensive-structure", order = "z[ds-debris-shield]", stack_size = 10}),
  u.copy_item("pumpjack", "ds-core-tap", vent_tint, {order = "b[fluids]-c[ds-core-tap]"}),
  u.copy_item("heating-tower", "ds-core-heater", heater_tint, {order = "z[ds-core-heater]"}),
  u.copy_item("big-mining-drill", "ds-core-drill", alloy_tint, {order = "a[items]-d[ds-core-drill]"}),
  u.copy_item("steam-turbine", "ds-superalloy-turbine", alloy_tint, {order = "f[nuclear-energy]-e[ds-superalloy-turbine]"})
})
u.building("ds-debris-shield", 20, {I("steel-plate", 100), I("processing-unit", 20), I("superconductor", 20), I("supercapacitor", 10)})
u.building("ds-core-tap", 5, {I("pumpjack", 1), I("tungsten-plate", 10), I("pipe", 10)})
u.building("ds-core-heater", 5, {I("heat-pipe", 5), I("steel-plate", 20), I("pipe", 10)})
u.building("ds-core-drill", 20, {I("big-mining-drill", 1), I("ds-superalloy", 20), I("electric-engine-unit", 20), I("processing-unit", 10)})
u.building("ds-superalloy-turbine", 10, {I("steam-turbine", 1), I("ds-superalloy", 20), I("pipe", 10)})

------------------------------------------------------------------ recipes
local function making(name, categories, time, ingredients, results, product, mark, fields)
  fields = fields or {}
  fields.icons, fields.subgroup = badge(product, mark), fields.subgroup or "ds-making"
  if #results > 1 then fields.main_product = product end
  recipe(name, categories, time, ingredients, results, fields)
end
local first_steps = {"ds-debris-shield"}
for index, ore in ipairs({"nickel-iron", "platinum-ore"}) do
  local name = "ds-crush-" .. ore
  recipe(name, {"ds-crushing"}, 1, {I("ds-" .. ore, 2)}, {I("ds-crushed-" .. ore, 2), I("stone", 1, 0.2)},
    {main_product = "ds-crushed-" .. ore, subgroup = "ds-ore-recipes", order = "a7" .. index})
  first_steps[#first_steps + 1] = name
end
making("ds-crush-icy-crust", {"ds-crushing"}, 2, {I("ds-icy-crust", 10)}, {I("ice", 10), I("carbon", 5)}, "ice", "ds-icy-crust", {subgroup = "ds-ore-recipes", order = "a73"})
making("ds-nickel-iron-smelting", {"metallurgy"}, 8, {I("ds-crushed-nickel-iron", 10)}, {I("iron-plate", 5), I("ds-nickel", 1), I("copper-plate", 1), I("sulfur", 1, 0.5)}, "iron-plate", "ds-crushed-nickel-iron")
making("ds-platinum-from-ore", {"ds-separation"}, 5, {I("ds-crushed-platinum-ore", 10)}, u.with_traces({I("ds-platinum", 2), I("ds-platinum-group-metals", 1)}), "ds-platinum", "ds-crushed-platinum-ore",
  {localised_description = {"recipe-description.ds-traces"}})
-- Oil without oil: carbon and hydrogen over a hot iron catalyst.
making("ds-carbon-liquefaction", {"chemistry", "cryogenics"}, 5, {I("carbon", 10), F("ds-hydrogen", 100)}, {F("heavy-oil", 40)}, "heavy-oil", "carbon", {subgroup = "ds-uses"})
making("ds-platinum-processing-unit", {"crafting-with-fluid", "electromagnetics"}, 10,
  {I("electronic-circuit", 10), I("advanced-circuit", 2), I("ds-silicon", 2), I("ds-platinum", 1), F("sulfuric-acid", 5)}, {I("processing-unit", 1)}, "processing-unit", "ds-platinum", {subgroup = "ds-uses"})
recipe("ds-superalloy", {"metallurgy"}, 10, {I("ds-nickel", 10), I("ds-chromium", 3), I("ds-cobalt", 1)}, {I("ds-superalloy", 5)})
recipe("ds-relict-science-pack", {"advanced-crafting", "cryogenics"}, 30, {I("ds-superalloy", 5), I("ds-platinum", 5), I("ds-magnesium", 10)}, {I("ds-relict-science-pack", 5)},
  {surface_conditions = here})

-- Nothing carries these away here, so each needs an outlet of its own.
for _, item in pairs({"iron-plate", "copper-plate", "carbon", "ice"}) do
  local layers = u.icon_of(item)
  layers[#layers + 1] = {icon = u.icons .. "dump.png"}
  recipe("ds-dump-" .. item, {"ds-crushing"}, 2, {I(item, 20)}, {},
    {icons = layers, subgroup = "ds-dump", order = "z-" .. item, allow_productivity = false, localised_name = {"recipe-name.ds-dump", {"item-name." .. item}}})
end

------------------------------------------------------------------ technologies
local landing = data.raw.technology["ds-discovery-shattered-planet"]
landing.icons = {{icon = planet.starmap_icon, icon_size = 512}}
landing.localised_description = {"technology-description.ds-discovery-shattered-planet"}
table.insert(landing.effects, {type = "unlock-space-location", space_location = spec.planet, use_icon_overlay_constant = true})
for _, name in ipairs(first_steps) do u.unlock(landing.name, name) end
for _, name in ipairs({"ds-crush-icy-crust", "ds-nickel-iron-smelting", "ds-platinum-from-ore", "ds-carbon-liquefaction", "ds-platinum-processing-unit"}) do u.unlock(landing.name, name) end
for _, needed in pairs({"ds-olivine-processing", "ds-platinum-catalysts"}) do table.insert(landing.prerequisites, needed) end

local packs = "alcspumey"
u.tech("ds-core-heat", space .. "heating-tower.png", {1.00, 0.70, 0.55}, 1000, 60, packs, {landing.name, "heating-tower", "nuclear-power"}, {"ds-core-tap", "ds-core-heater"})
u.tech("ds-superalloy", "ds-superalloy", nil, 1500, 60, packs, {landing.name, "ds-refractory-metals", "recycling"}, {"ds-superalloy", "ds-superalloy-turbine"})
u.tech("ds-deep-core-mining", space .. "big-mining-drill.png", alloy_tint, 1500, 60, packs, {"ds-core-heat", "ds-superalloy", "big-mining-drill"}, {"ds-core-drill"})
table.insert(data.raw.technology["ds-relict-science-pack"].prerequisites, "ds-superalloy")
u.unlock("ds-relict-science-pack", "ds-relict-science-pack")
