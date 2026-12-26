-- One job for each byproduct element that is a building or an item of its own. Recipes for old products are in chemistry.lua.
local u = require("prototypes.util")
local shared = require("shared")
local I, F, building, tech = u.I, u.F, u.building, u.tech
local base = "__base__/graphics/technology/"

-- A better version that replaces the vanilla one in place. The upgrade planner offers it unless `sideways` is set.
local function better(kind, source, name, tint, graphics, fields, sideways)
  local old = data.raw[kind][source]
  local entity = u.copy_entity(kind, source, name, tint, graphics)
  entity.fast_replaceable_group = old.fast_replaceable_group
  if not sideways then old.next_upgrade = name end
  for key, value in pairs(fields or {}) do entity[key] = value end
  data:extend({entity, u.copy_item(source, name, tint, {order = data.raw.item[source].order .. "-ds"})})
  return entity
end
-- An item without a building. `without` lists fields of the original it does not have.
local function item(kind, source, name, tint, fields, without)
  local copy = table.deepcopy(data.raw[kind][source])
  copy.name = name
  copy.icons = {{icon = copy.icon, tint = tint}}
  copy.icon, copy.pictures = nil, nil
  copy.order = copy.order .. "-ds"
  for key, value in pairs(fields or {}) do copy[key] = value end
  for _, key in pairs(without or {}) do copy[key] = nil end
  data:extend({copy})
  return copy
end

------------------------------------------------------------------ bittern
better("wall", "stone-wall", "ds-boron-carbide-wall", {0.50, 0.50, 0.56}, {"pictures"},
{
  max_health = 800,
  resistances =
  {
    {type = "physical", decrease = 6, percent = 40}, {type = "impact", decrease = 45, percent = 70}, {type = "explosion", decrease = 20, percent = 50},
    {type = "fire", percent = 100}, {type = "acid", percent = 90}, {type = "laser", percent = 80}
  }
})
u.recipe("ds-boron-carbide-wall", {"crafting"}, 5, {I("stone-wall", 5), I("ds-boron", 1), I("coal", 5)}, {I("ds-boron-carbide-wall", 5)}, {allow_productivity = false, auto_recycle = true})

local bromine_tint = {1.00, 0.55, 0.30}
local dummy = table.deepcopy(data.raw["smoke-with-trigger"]["poison-cloud-visual-dummy"])
dummy.name = "ds-bromine-cloud-visual-dummy"
dummy.color = {0.28, 0.09, 0.02, 0.32}
local cloud = table.deepcopy(data.raw["smoke-with-trigger"]["poison-cloud"])
cloud.name = "ds-bromine-cloud"
cloud.color = {0.90, 0.32, 0.10, 0.69}
local shell = table.deepcopy(data.raw.projectile["poison-capsule"])
shell.name = "ds-bromine-capsule"
u.tint(shell.animation, bromine_tint)
-- Point every link of the chain at its own copy: capsule, projectile, cloud, wisps of the cloud.
local function relink(node, links)
  for key, value in pairs(node) do
    if type(value) == "table" then relink(value, links) elseif links[value] and (key == "entity_name" or key == "projectile") then node[key] = links[value] end
  end
end
relink(cloud.created_effect, {["poison-cloud-visual-dummy"] = dummy.name})
relink(shell.action, {["poison-cloud"] = cloud.name})
cloud.action.action_delivery.target_effects.action.action_delivery.target_effects.damage.amount = 16
data:extend({dummy, cloud, shell})
local bomb = item("capsule", "poison-capsule", "ds-bromine-capsule", bromine_tint)
relink(bomb.capsule_action, {["poison-capsule"] = shell.name})
building("ds-bromine-capsule", 8, {I("poison-capsule", 1), I("ds-bromine", 1)})

local kit = item("capsule", "raw-fish", "ds-medical-kit", nil,
{
  icons = {{icon = "__base__/graphics/icons/repair-pack.png", tint = {1.00, 0.62, 0.62}}, {icon = u.icons .. "iodine.png", scale = 0.25, shift = {8, 8}}},
  subgroup = "capsule", order = "z[ds]-a", stack_size = 50, weight = 10000,
  inventory_move_sound = data.raw["repair-tool"]["repair-pack"].inventory_move_sound,
  pick_sound = data.raw["repair-tool"]["repair-pack"].pick_sound, drop_sound = data.raw["repair-tool"]["repair-pack"].drop_sound
}, {"spoil_ticks", "spoil_result", "send_to_orbit_mode"})
local effects = kit.capsule_action.attack_parameters.ammo_type.action.action_delivery.target_effects
effects[1].damage.amount = -250
effects[2].sound = table.deepcopy(data.raw["repair-tool"]["repair-pack"].pick_sound)
building("ds-medical-kit", 4, {I("ds-iodine", 1), I("plastic-bar", 2), I("iron-plate", 1)})

------------------------------------------------------------------ ore dusts
local turret = better("ammo-turret", "gun-turret", "ds-infrared-turret", {1.00, 0.72, 0.72}, {"folded_animation", "preparing_animation", "prepared_animation", "attacking_animation", "folding_animation", "graphics_set"})
turret.attack_parameters.range = 26
building("ds-infrared-turret", 8, {I("gun-turret", 1), I("ds-germanium", 2), I("advanced-circuit", 2)})

-- Drilling mud goes round and round in the hole, so it is a module and not used up. Only the deep drill takes it: module-limits.lua.
data:extend({{type = "module-category", name = "ds-drilling-mud"}})
item("module", "speed-module", "ds-drilling-mud", nil,
{
  icons = {{icon = data.raw.fluid.lubricant.icon, tint = {0.80, 0.62, 0.45}}, {icon = u.icons .. "barium.png", scale = 0.25, shift = {8, 8}}},
  localised_description = {"item-description.ds-drilling-mud"}, category = "ds-drilling-mud", order = "z[ds]-a",
  effect = {speed = 0.4}
}, {"color_hint", "beacon_tint", "art_style"})
building("ds-drilling-mud", 5, {I("ds-barium", 2), I("stone", 10), F("water", 100)}, {categories = {"crafting-with-fluid"}, auto_recycle = false})

------------------------------------------------------------------ rare earths
local inserter = better("inserter", "stack-inserter", "ds-terbium-stack-inserter", {0.72, 1.00, 0.76}, {"hand_base_picture", "hand_closed_picture", "hand_open_picture", "platform_picture"})
inserter.rotation_speed = inserter.rotation_speed * 1.5
inserter.extension_speed = inserter.extension_speed * 1.5
building("ds-terbium-stack-inserter", 1, {I("stack-inserter", 1), I("ds-terbium", 1), I("copper-cable", 10)})

better("lab", "lab", "ds-lutetium-lab", {1.00, 0.86, 0.60}, {"on_animation", "off_animation"}, {researching_speed = 2, energy_usage = "180kW"})
building("ds-lutetium-lab", 5, {I("lab", 1), I("ds-lutetium", 2), I("processing-unit", 5)})

local sampling = table.deepcopy(data.raw["selection-tool"]["ds-sampling-kit"])
sampling.name = "ds-thulium-sampling-kit"
sampling.icons = {{icon = sampling.icon, tint = {0.70, 0.90, 1.00}}}
sampling.icon = nil
sampling.order = "z[ds]-b"
data:extend({sampling})
building("ds-thulium-sampling-kit", 2, {I("ds-sampling-kit", 1), I("ds-thulium", 1), I("electronic-circuit", 5)}, {auto_recycle = false})

------------------------------------------------------------------ platinum metals
local rounds = item("ammo", "uranium-rounds-magazine", "ds-osmium-rounds-magazine", {0.62, 0.78, 1.00}, {order = "a[basic-clips]-d[ds-osmium]"})
for _, effect in pairs(rounds.ammo_type.action.action_delivery.target_effects) do if effect.type == "damage" then effect.damage.amount = 36 end end
u.recipe("ds-osmium-rounds-magazine", {"crafting"}, 20, {I("piercing-rounds-magazine", 10), I("ds-osmium", 1)}, {I("ds-osmium-rounds-magazine", 10)}, {allow_productivity = false, auto_recycle = true})

------------------------------------------------------------------ rare gas
better("heat-pipe", "heat-pipe", "ds-insulated-heat-pipe", {0.72, 0.86, 1.00}, {"connection_sprites"}, nil, true)
building("ds-insulated-heat-pipe", 1, {I("heat-pipe", 1), I("ds-aluminium-plate", 1), F("ds-krypton", 2)}, {categories = {"crafting-with-fluid"}})

-- The ion thruster takes xenon in both of its boxes, because the engine wants two. ds-job "ds-xenon" ds-job "ds-plutonium-238" ds-job "ds-americium"
local ion_tint = {0.62, 0.72, 1.00}
local ion = u.copy_entity("thruster", "thruster", "ds-ion-thruster", ion_tint, {"graphics_set", "plumes"})
for _, key in pairs({"fuel_fluid_box", "oxidizer_fluid_box"}) do
  ion[key].filter = "ds-xenon"
  ion[key].volume = 20
end
ion.min_performance = {fluid_volume = 0.1, fluid_usage = 0.000125, effectivity = 400}
ion.max_performance = {fluid_volume = 0.8, fluid_usage = 0.00125, effectivity = 204}
data.raw.fluid["ds-xenon"].fuel_value = data.raw.fluid["thruster-fuel"].fuel_value -- without one the engine gives no thrust
data:extend({ion, u.copy_item("thruster", "ds-ion-thruster", ion_tint, {order = data.raw.item.thruster.order .. "-ds"})})
building("ds-ion-thruster", 10, {I("low-density-structure", 5), I("processing-unit", 10), I("electric-engine-unit", 5), I("copper-cable", 50)})

------------------------------------------------------------------ reactor products
data:extend({{type = "fuel-category", name = "ds-radioisotope"}, {type = "fuel-category", name = "ds-strong-radioisotope"}, {type = "fuel-category", name = "ds-polonium"}})
local function fuel(name, category, megajoules)
  local isotope = data.raw.item[name]
  isotope.fuel_categories = {category}
  isotope.fuel_value = megajoules .. "MJ"
end
for name, megajoules in pairs(shared.radioisotope_fuel) do fuel(name, "ds-radioisotope", megajoules) end
table.insert(data.raw.item["ds-plutonium-238"].fuel_categories, "ds-strong-radioisotope")
fuel("ds-polonium", "ds-polonium", shared.polonium_fuel)

local generator_tint = {0.72, 1.00, 0.86}
local generator = u.copy_entity("burner-generator", "burner-generator", "ds-radioisotope-generator", generator_tint, {"animation"})
generator.hidden = nil
generator.minable.mining_time = 0.3
generator.burner =
{
  type = "burner", fuel_categories = {"ds-radioisotope"}, effectivity = 1, fuel_inventory_size = 1, burnt_inventory_size = 1,
  light_flicker = {color = {0, 0, 0}, minimum_intensity = 0, maximum_intensity = 0}
}
data:extend({generator, u.copy_item("steam-engine", "ds-radioisotope-generator", generator_tint, {order = "f[ds]-a"})})
building("ds-radioisotope-generator", 10, {I("ds-tellurium", 5), I("steel-plate", 20), I("ds-lead-plate", 20), I("copper-plate", 50), I("processing-unit", 5)})

-- Plutonium-238 gives off its heat faster. The engine ties power to the generator and not to the fuel, so it takes one of its own.
local strong_tint = {1.00, 0.70, 0.52}
local strong = u.copy_entity("burner-generator", "burner-generator", "ds-plutonium-generator", strong_tint, {"animation"})
strong.hidden = nil
strong.minable.mining_time = 0.3
strong.max_power_output = "3MW"
strong.burner = table.deepcopy(generator.burner)
strong.burner.fuel_categories = {"ds-strong-radioisotope"}
data:extend({strong, u.copy_item("steam-engine", "ds-plutonium-generator", strong_tint, {order = "f[ds]-b"})})
building("ds-plutonium-generator", 10, {I("ds-radioisotope-generator", 1), I("ds-tellurium", 5), I("copper-plate", 100), I("processing-unit", 5)})

-- Two thirds of the size of a heating tower: every sprite and offset shrinks with it.
local heater_tint = {0.62, 0.95, 1.00}
local heater = u.copy_entity("reactor", "heating-tower", "ds-polonium-heater", heater_tint, {"picture"})
local function shrink(node)
  if node.filename or node.filenames then
    node.scale = (node.scale or 1) * 2 / 3
    if node.shift then node.shift = {(node.shift[1] or node.shift.x) * 2 / 3, (node.shift[2] or node.shift.y) * 2 / 3} end
  end
  for _, child in pairs(node) do if type(child) == "table" then shrink(child) end end
end
for _, key in pairs({"picture", "working_light_picture", "water_reflection"}) do if heater[key] then shrink(heater[key]) end end
if heater.heat_buffer.heat_picture then shrink(heater.heat_buffer.heat_picture) end
for _, key in pairs({"connection_patches_connected", "connection_patches_disconnected", "heat_connection_patches_connected", "heat_connection_patches_disconnected", "circuit_connector", "circuit_wire_max_distance"}) do heater[key] = nil end
heater.surface_conditions = nil
heater.collision_box = {{-0.8, -0.8}, {0.8, 0.8}}
heater.selection_box = {{-1, -1}, {1, 1}}
heater.max_health = 200
heater.consumption = "2MW"
heater.energy_source =
{
  type = "burner", fuel_categories = {"ds-polonium"}, effectivity = 1, fuel_inventory_size = 1, burnt_inventory_size = 1,
  light_flicker = {color = {0, 0, 0}, minimum_intensity = 0, maximum_intensity = 0}
}
heater.heat_buffer.max_temperature = 500
heater.heat_buffer.specific_heat = "1MJ"
local connections = {}
for _, offset in pairs({-0.5, 0.5}) do
  connections[#connections + 1] = {position = {offset, -0.5}, direction = defines.direction.north}
  connections[#connections + 1] = {position = {offset, 0.5}, direction = defines.direction.south}
  connections[#connections + 1] = {position = {-0.5, offset}, direction = defines.direction.west}
  connections[#connections + 1] = {position = {0.5, offset}, direction = defines.direction.east}
end
heater.heat_buffer.connections = connections
data:extend({heater, u.copy_item("heating-tower", "ds-polonium-heater", heater_tint, {order = "z[ds]-d"})})
building("ds-polonium-heater", 4, {I("steel-plate", 10), I("ds-lead-plate", 10), I("heat-pipe", 5)})

better("boiler", "heat-exchanger", "ds-technetium-heat-exchanger", {0.80, 0.78, 1.00}, {"pictures"}, {energy_consumption = "20MW"})
building("ds-technetium-heat-exchanger", 5, {I("heat-exchanger", 1), I("ds-technetium", 5), I("steel-plate", 10)})

-- Radon creeps up through the rock, and richer rock below lets more of it through.
local tracer = table.deepcopy(data.raw.capsule["ds-medical-kit"])
tracer.name = "ds-radon-tracer"
tracer.icons = {{icon = data.raw.fluid.steam.icon, tint = {0.62, 1.00, 0.50}}, {icon = u.icons .. "radon.png", scale = 0.25, shift = {8, 8}}}
tracer.subgroup, tracer.order = "tool", "z[ds]-c"
tracer.spoil_ticks, tracer.spoil_result = data.raw.item["ds-radon"].spoil_ticks, "ds-lead-plate"
tracer.capsule_action.attack_parameters.ammo_type.action.action_delivery.target_effects = {{type = "script", effect_id = "ds-radon-tracer"}}
data:extend({tracer})
building("ds-radon-tracer", 2, {I("ds-radon", 1), I("iron-plate", 2), I("plastic-bar", 1)}, {auto_recycle = false})

------------------------------------------------------------------ technologies
tech("ds-halogens", "ds-bromine", nil, 200, 30, "alcw", {"ds-brine-chemistry", "military-3"}, {"ds-boron-carbide-wall", "ds-bromine-capsule", "ds-medical-kit"})
tech("ds-infrared-sights", base .. "gun-turret.png", {1.00, 0.72, 0.72}, 200, 30, "alcw", {"ds-mix-separation", "gun-turret", "military-science-pack"}, {"ds-infrared-turret"})
tech("ds-drilling-mud", "ds-drilling-mud", nil, 200, 30, "alc", {"ds-mix-separation", "ds-prospecting", "modules"}, {"ds-drilling-mud"})
tech("ds-rare-earth-instruments", "ds-lutetium-lab", nil, 500, 30, "alcse", {"ds-rare-earths", "processing-unit"}, {"ds-lutetium-lab", "ds-thulium-sampling-kit"})
tech("ds-terbium-stack-inserter", "ds-terbium-stack-inserter", nil, 1000, 60, "alcspuge", {"ds-rare-earths", "stack-inserter"}, {"ds-terbium-stack-inserter"})
tech("ds-osmium-rounds", "ds-osmium-rounds-magazine", nil, 1000, 45, "alcspuw", {"ds-platinum-catalysts", "military-4"}, {"ds-osmium-rounds-magazine"})
tech("ds-rare-gas-devices", "ds-ion-thruster", nil, 500, 30, "alcs", {"ds-gas-separation", "ds-space-thermal-control", "space-platform-thruster", "processing-unit", "low-density-structure"},
  {"ds-insulated-heat-pipe", "ds-ion-thruster"})
tech("ds-radioisotope-heat", "ds-radioisotope-generator", nil, 500, 30, "alcp", {"ds-isotopes", "processing-unit"}, {"ds-radioisotope-generator", "ds-plutonium-generator", "ds-polonium-heater", "ds-technetium-heat-exchanger"})
tech("ds-radon-tracer", "ds-radon-tracer", nil, 300, 30, "alcp", {"ds-isotopes", "ds-prospecting"}, {"ds-radon-tracer"})
