-- Equipment tiers. Every tier is a tinted copy of the first one, about 1.5 times as strong as the tier below,
-- and is made from one piece of that tier.
local u = require("prototypes.util")
local shared = require("shared")
local I, F, badge = u.I, u.F, u.badge
local base = "__base__/graphics/technology/"
local space = "__space-age__/graphics/technology/"

local tints = {[2] = {1.00, 0.80, 0.45}, [3] = {0.80, 0.62, 1.00}, [4] = {1.00, 0.45, 0.45}}

-- Pieces of every tier weigh what the first one weighs. Left alone, the game would count all the metal in them,
-- and a rocket could hardly lift a solar panel.
local weights =
{
  ["solar-panel"] = 20000, ["chemical-plant"] = 100000, ["construction-robot"] = 20000, ["logistic-robot"] = 20000, ["electric-mining-drill"] = 20000,
  ["ds-refrigerated-chest"] = 20000, ["ds-cryogenic-vault"] = 100000, ["ds-prospector-radar"] = 25000
}

local function layers_of(source, tier)
  local layers = u.icon_of(source)
  for _, layer in pairs(layers) do layer.tint = tints[tier] end
  layers[#layers + 1] = {icon = "__base__/graphics/icons/signal/signal_" .. tier .. ".png", icon_size = 64, scale = 0.2, shift = {9, 9}, draw_background = true}
  return layers
end

local graphics = {"graphics_set", "wet_mining_graphics_set", "integration_patch", "picture", "pictures", "overlay", "lower_layer_picture",
  "folded_animation", "preparing_animation", "prepared_animation", "folding_animation", "idle", "in_motion", "working"}

-- One tier: the entity, its item, and the link that lets an upgrade planner replace the tier below in place.
local function tier(kind, source, number, below, name, item_fields)
  local entity = table.deepcopy(data.raw[kind][source])
  entity.name = name
  entity.icons, entity.icon = layers_of(source, number), nil
  entity.minable.result = name
  entity.next_upgrade = nil
  entity.factoriopedia_simulation = nil
  for _, key in pairs(graphics) do u.tint(entity[key], tints[number]) end
  if not kind:find("robot") then
    -- Vanilla machines have a group already. Those of the mod get one that only their own tiers share.
    data.raw[kind][source].fast_replaceable_group = data.raw[kind][source].fast_replaceable_group or source
    entity.fast_replaceable_group = data.raw[kind][source].fast_replaceable_group
    data.raw[kind][below].next_upgrade = name
  end
  local item = table.deepcopy(data.raw.item[source])
  item.name, item.place_result = name, name
  item.icons, item.icon, item.pictures = table.deepcopy(entity.icons), nil, nil
  item.order = item.order .. "-t" .. number
  item.weight = item.weight or weights[source]
  for key, value in pairs(item_fields or {}) do item[key] = value end
  data:extend({entity, item})
  return entity
end

local function field(entity, key, value)
  entity.custom_tooltip_fields = entity.custom_tooltip_fields or {}
  table.insert(entity.custom_tooltip_fields, {name = {"ds-tooltip." .. key}, value = value})
end

local function tiers(second, third)
  local number = 1
  return function()
    number = number + 1
    if number == 2 then return 2, second elseif number == 3 then return 3, third end
  end
end

local fluid = {categories = {"crafting-with-fluid"}}
local function made(name, time, ingredients, with_fluid)
  u.building(name, time, ingredients, with_fluid and table.deepcopy(fluid))
end
-- A second route to a tier. Recycling follows the first one, so this one is never recycled.
local function route(name, product, mark, time, ingredients, with_fluid)
  u.recipe(name, with_fluid and {"crafting-with-fluid"} or {"crafting"}, time, ingredients, {I(product, 1)},
    {icons = badge(product, mark), subgroup = data.raw.item[product].subgroup, order = data.raw.item[product].order .. "-z", allow_productivity = false})
end

------------------------------------------------------------------ thrusters
-- Thrust is fuel burnt times effectivity. All tiers burn the same, so more thrust is also less fuel for the same thrust.
local first = data.raw.thruster.thruster
local today = {min = first.min_performance.effectivity, max = first.max_performance.effectivity}
local function thrust(entity, factor)
  entity.min_performance.effectivity = today.min * factor
  entity.max_performance.effectivity = today.max * factor
end
thrust(tier("thruster", "thruster", 2, "thruster", "ds-thruster-2"), 1)
thrust(tier("thruster", "thruster", 3, "ds-thruster-2", "ds-thruster-3"), 1.5)
thrust(tier("thruster", "thruster", 4, "ds-thruster-3", "ds-thruster-4"), 2.25)
thrust(first, 1 / 1.5)
made("ds-thruster-2", 20, {I("thruster", 1), I("ds-titanium", 100), I("processing-unit", 10)})
route("ds-argon-thruster-2", "ds-thruster-2", "ds-argon", 20, {I("thruster", 1), I("ds-titanium", 60), I("processing-unit", 10), F("ds-argon", 200)}, true)
made("ds-thruster-3", 30, {I("ds-thruster-2", 1), I("ds-titanium", 150), I("ds-nickel", 150), I("ds-cobalt", 150), I("ds-rhenium", 2), I("processing-unit", 20)})
made("ds-thruster-4", 40, {I("ds-thruster-3", 1), I("ds-niobium", 200), I("ds-hafnium", 5), I("quantum-processor", 10)})

------------------------------------------------------------------ radiators
field(data.raw["simple-entity-with-owner"]["ds-radiator"], "radiator-tiles", tostring(shared.radiators["ds-radiator"]))
data.raw.item["ds-radiator"].weight = 20000
for number, weight in tiers(13000, 9000) do
  local name = "ds-radiator-" .. number
  local radiator = tier("simple-entity-with-owner", "ds-radiator", number, number == 2 and "ds-radiator" or "ds-radiator-2", name, {weight = weight})
  radiator.custom_tooltip_fields = nil
  field(radiator, "radiator-tiles", tostring(shared.radiators[name]))
end
made("ds-radiator-2", 5, {I("ds-radiator", 1), I("ds-titanium", 20)})
made("ds-radiator-3", 8, {I("ds-radiator-2", 1), I("ds-titanium", 30), I("ds-magnesium", 30), I("ds-beryllium", 2)})

------------------------------------------------------------------ solar panels
for number, spec in tiers({"90kW", 0.15}, {"135kW", 0.3}) do
  local panel = tier("solar-panel", "solar-panel", number, number == 2 and "solar-panel" or "ds-solar-panel-2", "ds-solar-panel-" .. number)
  panel.production = spec[1]
  panel.performance_at_night = spec[2]
  field(panel, "night-output", {"ds-tooltip.percent", tostring(spec[2] * 100)})
end
made("ds-solar-panel-2", 10, {I("solar-panel", 1), I("ds-silicon", 5), I("ds-phosphorus", 5)})
made("ds-solar-panel-3", 15, {I("ds-solar-panel-2", 1), I("ds-nickel", 8), I("ds-gallium", 1), I("ds-arsenic", 2)})

------------------------------------------------------------------ chemical plants
-- Power for one batch stays the same. Pollution for one batch halves with each tier. The categories are copied again
-- in equipment-late.lua, after every other part has added its own.
for number, spec in tiers({1.5, "315kW", 3}, {2.25, "470kW", 2.25}) do
  local plant = tier("assembling-machine", "chemical-plant", number, number == 2 and "chemical-plant" or "ds-chemical-plant-2", "ds-chemical-plant-" .. number)
  plant.crafting_speed = spec[1]
  plant.energy_usage = spec[2]
  plant.energy_source.emissions_per_minute = {pollution = spec[3]}
end
made("ds-chemical-plant-2", 8, {I("chemical-plant", 1), I("ds-chromium", 20), I("ds-nickel", 20), I("advanced-circuit", 5)})
made("ds-chemical-plant-3", 12, {I("ds-chemical-plant-2", 1), I("ds-platinum", 30), I("ds-rhodium", 1), I("processing-unit", 5)})

------------------------------------------------------------------ robots
for _, kind in pairs({"construction-robot", "logistic-robot"}) do
  local original = data.raw[kind][kind]
  for number, factor in tiers(1.5, 2.25) do
    local robot = tier(kind, kind, number, nil, "ds-" .. kind .. "-" .. number)
    robot.speed = original.speed * factor
    robot.max_energy = tonumber(original.max_energy:match("^[%d.]+")) * factor .. "MJ"
  end
  local second = "ds-" .. kind .. "-2"
  made(second, 2, {I(kind, 1), I("ds-neodymium", 5)})
  route("ds-praseodymium-" .. kind .. "-2", second, "ds-praseodymium", 2, {I(kind, 1), I("ds-neodymium", 2), I("ds-praseodymium", 1)})
  made("ds-" .. kind .. "-3", 4, {I(second, 1), I("ds-neodymium", 8), I("ds-dysprosium", 2), I("ds-scandium", 1)})
end

------------------------------------------------------------------ mining drills
for number, spec in tiers({0.75, "135kW", 15, 3.49}, {1.125, "200kW", 22, 4.49}) do
  local drill = tier("mining-drill", "electric-mining-drill", number, number == 2 and "electric-mining-drill" or "ds-electric-mining-drill-2", "ds-electric-mining-drill-" .. number)
  drill.mining_speed = spec[1]
  drill.energy_usage = spec[2]
  drill.energy_source.emissions_per_minute = {pollution = spec[3]}
  drill.resource_searching_radius = spec[4]
end
made("ds-electric-mining-drill-2", 5, {I("electric-mining-drill", 1), I("tungsten-plate", 20), I("electric-engine-unit", 2)})
made("ds-electric-mining-drill-3", 8, {I("ds-electric-mining-drill-2", 1), I("tungsten-plate", 30), I("ds-cobalt", 30), I("ds-vanadium", 2), I("processing-unit", 2)})

------------------------------------------------------------------ reactors
local helium = tier("reactor", "nuclear-reactor", 3, "nuclear-reactor", "ds-nuclear-reactor-3")
helium.consumption = "90MW"
helium.energy_source.effectivity = 1.5
local thorium = tier("reactor", "nuclear-reactor", 4, "ds-nuclear-reactor-3", "ds-nuclear-reactor-4")
thorium.consumption = "160MW"
thorium.energy_source.fuel_categories = {"ds-thorium"}
made("ds-nuclear-reactor-3", 20, {I("nuclear-reactor", 1), I("uranium-238", 150), I("processing-unit", 50), F("ds-helium", 3000)}, true)
made("ds-nuclear-reactor-4", 30, {I("ds-nuclear-reactor-3", 1), I("ds-thorium", 200), I("ds-zirconium", 200), I("quantum-processor", 50), F("ds-helium", 4000)}, true)

local cell_tint = {0.55, 0.95, 1.00}
data:extend({{type = "fuel-category", name = "ds-thorium"}})
for _, source in pairs({"uranium-fuel-cell", "depleted-uranium-fuel-cell"}) do
  local item = table.deepcopy(data.raw.item[source])
  item.name = "ds-" .. source:gsub("uranium", "thorium")
  item.icons, item.icon, item.pictures = {{icon = item.icon, tint = cell_tint}}, nil, nil
  item.order = item.order .. "-t"
  if item.fuel_value then item.fuel_value, item.fuel_categories, item.burnt_result = "32GJ", {"ds-thorium"}, "ds-depleted-thorium-fuel-cell" end
  data:extend({item})
end
-- Ten cells burn ten thorium. The uranium-233 that starts them is bred again while they burn, exactly as much as went in,
-- so neither recipe takes any bonus.
u.recipe("ds-thorium-fuel-cell", {"crafting"}, 10, {I("iron-plate", 10), I("ds-thorium", 19), I("ds-uranium-233", 1)}, {{type = "item", name = "ds-thorium-fuel-cell", amount = 10, ignored_by_productivity = 10}},
  {subgroup = "uranium-processing", allow_productivity = false})
u.recipe("ds-thorium-fuel-reprocessing", {"centrifuging"}, 60, {I("ds-depleted-thorium-fuel-cell", 10)}, {u.K("ds-uranium-233", 1), u.K("ds-thorium", 9)},
  {icons = badge("ds-uranium-233", "ds-depleted-thorium-fuel-cell"), main_product = "ds-uranium-233", subgroup = "uranium-processing", order = "b[uranium-products]-b[nuclear-fuel-reprocessing]-t",
   allow_productivity = false, allow_quality = false, allow_decomposition = false})

------------------------------------------------------------------ laser turrets
for number, spec in tiers({3, 27, 600}, {4.5, 30, 450}) do
  local turret = tier("electric-turret", "laser-turret", number, number == 2 and "laser-turret" or "ds-laser-turret-2", "ds-laser-turret-" .. number)
  local attack = turret.attack_parameters
  attack.damage_modifier, attack.range = spec[1], spec[2]
  attack.ammo_type.energy_consumption = spec[3] .. "kJ"
  attack.ammo_type.action.action_delivery.max_length = spec[2]
  turret.energy_source.buffer_capacity = (spec[3] + 1) .. "kJ"
end
made("ds-laser-turret-2", 20, {I("laser-turret", 1), I("holmium-plate", 5), I("ds-yttrium", 2), I("battery", 4)})
made("ds-laser-turret-3", 25, {I("ds-laser-turret-2", 1), I("ds-erbium", 2), I("ds-ytterbium", 1), I("processing-unit", 2), F("fluorine", 160)}, true)

------------------------------------------------------------------ cold storage
for _, source in pairs({"ds-refrigerated-chest", "ds-cryogenic-vault"}) do
  local function spoiling(entity) field(entity, "spoil-speed", {"ds-tooltip.percent", string.format("%.3g", 100 * (1 - shared.cooling[entity.name]))}) end
  for number = 2, 3 do spoiling(tier("container", source, number, number == 2 and source or source .. "-2", source .. "-" .. number)) end
  spoiling(data.raw.container[source])
end
made("ds-refrigerated-chest-2", 5, {I("ds-refrigerated-chest", 1), I("ds-gadolinium", 1), F("ds-nitrogen", 100)}, true)
made("ds-refrigerated-chest-3", 8, {I("ds-refrigerated-chest-2", 1), I("processing-unit", 1), F("ds-helium", 160)}, true)
made("ds-cryogenic-vault-2", 10, {I("ds-cryogenic-vault", 1), I("ds-gadolinium", 2), F("ds-nitrogen", 400)}, true)
made("ds-cryogenic-vault-3", 15, {I("ds-cryogenic-vault-2", 1), I("processing-unit", 5), F("ds-helium", 600)}, true)

------------------------------------------------------------------ prospector radars
-- The near scan happens about once a second. More often would redraw a hundred chunks many times a second for nothing.
for number, spec in tiers({36, 3, "1200kW", "1200kJ"}, {54, 4, "2400kW", "2400kJ"}) do
  local radar = tier("radar", "ds-prospector-radar", number, number == 2 and "ds-prospector-radar" or "ds-prospector-radar-2", "ds-prospector-radar-" .. number)
  radar.max_distance_of_sector_revealed, radar.max_distance_of_nearby_sector_revealed = spec[1], spec[2]
  radar.energy_usage, radar.energy_per_nearby_scan = spec[3], spec[4]
end
made("ds-prospector-radar-2", 10, {I("ds-prospector-radar", 1), I("ds-cobalt", 100), I("ds-samarium", 10), I("advanced-circuit", 20)})
made("ds-prospector-radar-3", 15, {I("ds-prospector-radar-2", 1), I("ds-thallium", 5), I("processing-unit", 20), F("ds-helium", 3000)}, true)

------------------------------------------------------------------ technologies
-- Each one needs the packs of every place its materials come from. Zirconium takes magnesium, hence the olivine.
local function tech(name, icon, number, count, codes, prerequisites, recipes) u.tech(name, icon, tints[number], count, 60, codes, prerequisites, recipes) end
tech("ds-thruster-2", space .. "space-platform-thruster.png", 2, 500, "alcsm", {"space-platform-thruster", "ds-refractory-metals", "ds-gas-separation"}, {"ds-thruster-2", "ds-argon-thruster-2"})
tech("ds-thruster-3", space .. "space-platform-thruster.png", 3, 1500, "alcspumeg", {"ds-thruster-2", "advanced-asteroid-processing", "electromagnetic-science-pack", "ds-mix-separation"}, {"ds-thruster-3"})
tech("ds-thruster-4", space .. "space-platform-thruster.png", 4, 2500, "alcspumegyr", {"ds-thruster-3", "quantum-processor", "ds-olivine-processing", "ds-niobium-refining", "ds-zirconium-refining"}, {"ds-thruster-4"})
tech("ds-radiator-2", base .. "solar-energy.png", 2, 300, "alcsm", {"ds-space-thermal-control", "ds-refractory-metals"}, {"ds-radiator-2"})
tech("ds-radiator-3", base .. "solar-energy.png", 3, 1000, "alcspumg", {"ds-radiator-2", "ds-olivine-processing", "ds-mix-separation"}, {"ds-radiator-3"})
tech("ds-solar-panel-2", base .. "solar-energy.png", 2, 300, "alcsg", {"solar-energy", "ds-silicon-refining", "ds-phosphorus"}, {"ds-solar-panel-2"})
tech("ds-solar-panel-3", base .. "solar-energy.png", 3, 1000, "alcspug", {"ds-solar-panel-2", "advanced-asteroid-processing", "ds-mix-separation"}, {"ds-solar-panel-3"})
tech("ds-chemical-plant-2", base .. "oil-processing.png", 2, 500, "alcspumg", {"oil-processing", "ds-refractory-metals", "advanced-asteroid-processing"}, {"ds-chemical-plant-2"})
tech("ds-chemical-plant-3", base .. "oil-processing.png", 3, 1500, "alcspumg", {"ds-chemical-plant-2", "ds-platinum-catalysts"}, {"ds-chemical-plant-3"})
tech("ds-robots-2", base .. "logistic-robotics.png", 2, 400, "alcse", {"construction-robotics", "logistic-robotics", "ds-rare-earths"},
  {"ds-construction-robot-2", "ds-praseodymium-construction-robot-2", "ds-logistic-robot-2", "ds-praseodymium-logistic-robot-2"})
tech("ds-robots-3", base .. "logistic-robotics.png", 3, 1000, "alcsume", {"ds-robots-2", "utility-science-pack", "ds-refractory-metals"}, {"ds-construction-robot-3", "ds-logistic-robot-3"})
tech("ds-electric-mining-drill-2", base .. "electric-mining-drill.png", 2, 300, "alcsm", {"electric-mining-drill", "electric-engine", "metallurgic-science-pack", "tungsten-steel"}, {"ds-electric-mining-drill-2"})
tech("ds-electric-mining-drill-3", base .. "electric-mining-drill.png", 3, 1000, "alcspme", {"ds-electric-mining-drill-2", "production-science-pack", "electromagnetic-science-pack", "ds-mix-separation"}, {"ds-electric-mining-drill-3"})
tech("ds-nuclear-reactor-3", base .. "nuclear-power.png", 3, 1500, "alcspy", {"nuclear-power", "ds-helium"}, {"ds-nuclear-reactor-3"})
tech("ds-nuclear-reactor-4", base .. "nuclear-power.png", 4, 3000, "alcspumegyr", {"ds-nuclear-reactor-3", "quantum-processor", "ds-isotopes", "ds-olivine-processing", "ds-zirconium-refining", "ds-thorium-breeding"},
  {"ds-nuclear-reactor-4", "ds-thorium-fuel-cell", "ds-thorium-fuel-reprocessing"})
tech("ds-laser-turret-2", base .. "laser-turret.png", 2, 400, "alwcse", {"laser-turret", "ds-rare-earths"}, {"ds-laser-turret-2"})
tech("ds-laser-turret-3", base .. "laser-turret.png", 3, 1000, "alwcsey", {"ds-laser-turret-2", "cryogenic-science-pack"}, {"ds-laser-turret-3"})
tech("ds-refrigeration-2", base .. "logistics-2.png", 2, 300, "alcsge", {"ds-refrigeration", "ds-gas-separation", "ds-rare-earths", "agricultural-science-pack"}, {"ds-refrigerated-chest-2"})
tech("ds-refrigeration-3", base .. "logistics-2.png", 3, 1000, "alcsgey", {"ds-refrigeration-2", "ds-helium"}, {"ds-refrigerated-chest-3"})
tech("ds-cryogenic-storage-2", space .. "cryogenic-plant.png", 2, 1000, "alcsgey", {"ds-cryogenic-storage", "ds-refrigeration-2"}, {"ds-cryogenic-vault-2"})
tech("ds-cryogenic-storage-3", space .. "cryogenic-plant.png", 3, 1500, "alcsgey", {"ds-cryogenic-storage-2", "ds-helium"}, {"ds-cryogenic-vault-3"})
tech("ds-prospector-radar-2", base .. "radar.png", 2, 500, "alcse", {"ds-prospecting", "ds-rare-earths"}, {"ds-prospector-radar-2"})
tech("ds-prospector-radar-3", base .. "radar.png", 3, 1500, "alcsey", {"ds-prospector-radar-2", "ds-helium"}, {"ds-prospector-radar-3"})
