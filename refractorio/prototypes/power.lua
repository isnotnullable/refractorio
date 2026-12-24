-- Voltage tiers 4 to 7, the platform relay, beams between planets and power cells.
local u = require("prototypes.util")
local shared = require("shared")
local I, F = u.I, u.F
local base = "__base__/graphics/technology/"
local base_icons = "__base__/graphics/icons/"

data:extend(
{
  {type = "item-subgroup", name = "ds-power-links", group = "production", order = "b[energy]-z1"},
  {type = "item-subgroup", name = "ds-power-cells", group = "production", order = "b[energy]-z2"},
  {type = "recipe-category", name = "ds-cell-charging"}
})
local fluid_crafting = {"crafting-with-fluid"}

------------------------------------------------------------------ lines
local tints =
{
  ehv = {0.62, 0.95, 0.55}, uhv = {1.00, 0.92, 0.45}, sc = {0.45, 0.85, 1.00}, nb = {0.80, 0.62, 1.00}
}
local function tower(name, tint, reach, supply, order)
  local entity = u.copy_entity("electric-pole", "big-electric-pole", name, tint, {"pictures"})
  entity.fast_replaceable_group = "big-electric-pole"
  entity.maximum_wire_distance = reach
  entity.supply_area_distance = supply
  data:extend({entity, u.copy_item("big-electric-pole", name, tint, {order = "a[energy]-c[big-electric-pole]-" .. order})})
end
-- 1.5 reaches half a tile past the foot of a tower, so only what stands beside it is fed.
tower("ds-extra-high-tower", tints.ehv, 36, 2, "i")
tower("ds-ultra-high-tower", tints.uhv, 40, 2, "j")
tower("ds-superconducting-tower", tints.sc, 44, 1.5, "k")
tower("ds-niobium-tower", tints.nb, 48, 1.5, "l")

local function substation(name, tint, reach, supply, order)
  local entity = u.copy_entity("electric-pole", "substation", name, tint, {"pictures"})
  entity.fast_replaceable_group = "substation"
  entity.maximum_wire_distance = reach
  entity.supply_area_distance = supply
  data:extend({entity, u.copy_item("substation", name, tint, {order = "a[energy]-d[substation]-" .. order})})
end
data.raw["electric-pole"]["substation"].fast_replaceable_group = "substation"
substation("ds-extra-high-substation", tints.ehv, 20, 10, "a")
substation("ds-ultra-high-substation", tints.uhv, 22, 11, "b")

for index, key in ipairs({"ehv", "uhv", "sc", "nb"}) do
  local name = "ds-transformer-" .. key
  local entity = u.copy_entity("power-switch", "power-switch", name, tints[key], {"power_on_animation"})
  entity.wire_max_distance = 30
  data:extend({entity, u.copy_item("power-switch", name, tints[key], {subgroup = "energy-pipe-distribution", order = "a[energy]-f" .. index, stack_size = 20})})
end

u.building("ds-extra-high-tower", 1, {I("steel-plate", 5), I("ds-titanium", 4), I("ds-chromium", 2), I("copper-cable", 8)})
u.building("ds-extra-high-substation", 2, {I("substation", 1), I("ds-titanium", 10), I("ds-chromium", 5), I("advanced-circuit", 5)})
u.building("ds-transformer-ehv", 6, {I("steel-plate", 40), I("ds-titanium", 20), I("ds-chromium", 10), I("ds-silver", 5), I("copper-cable", 200)})

u.building("ds-ultra-high-tower", 1, {I("steel-plate", 5), I("ds-titanium", 4), I("holmium-plate", 2), F("ds-nitrogen", 50)}, {categories = fluid_crafting})
u.building("ds-ultra-high-substation", 2, {I("ds-extra-high-substation", 1), I("ds-titanium", 10), I("holmium-plate", 5), F("ds-nitrogen", 100)}, {categories = fluid_crafting})
u.building("ds-transformer-uhv", 8, {I("steel-plate", 60), I("ds-titanium", 30), I("holmium-plate", 20), I("ds-silver", 10), I("copper-cable", 400), F("ds-nitrogen", 200)}, {categories = fluid_crafting})

u.building("ds-superconducting-tower", 2, {I("steel-plate", 5), I("superconductor", 4), F("ds-helium", 40)}, {categories = fluid_crafting})
-- Indium seals hold helium in, so three quarters less is lost while the line is filled.
u.recipe("ds-indium-superconducting-tower", fluid_crafting, 2, {I("steel-plate", 5), I("superconductor", 4), I("ds-indium", 1), F("ds-helium", 10)}, {I("ds-superconducting-tower", 1)},
  {icons = u.badge("ds-superconducting-tower", "ds-indium"), subgroup = "energy-pipe-distribution", order = "a[energy]-c[big-electric-pole]-k2", allow_productivity = false})
u.building("ds-transformer-sc", 10, {I("steel-plate", 60), I("superconductor", 50), I("ds-silver", 20), F("ds-helium", 400)}, {categories = fluid_crafting})

u.building("ds-niobium-tower", 2, {I("steel-plate", 5), I("ds-niobium", 5), I("ds-titanium", 5), F("ds-helium", 40)}, {categories = fluid_crafting})
u.building("ds-transformer-nb", 12, {I("steel-plate", 60), I("ds-niobium", 50), I("ds-titanium", 50), I("ds-silver", 20), F("ds-helium", 400)}, {categories = fluid_crafting})

------------------------------------------------------------------ relay and beams
-- The dish is the radar, turning. Its sheet of 64 directions is played as an animation.
local function dish(tint, size)
  local layers = table.deepcopy(data.raw.radar.radar.pictures.layers)
  for _, layer in pairs(layers) do
    layer.frame_count, layer.direction_count = layer.direction_count, nil
    layer.apply_projection = nil
    layer.animation_speed = 0.25
    layer.scale = (layer.scale or 1) * size
    layer.shift = {layer.shift[1] * size, layer.shift[2] * size}
  end
  local animation = {layers = layers}
  u.tint(animation, tint)
  return animation
end

-- `way` is input for what draws from a grid and output for what feeds one.
local function link(name, tint, mark, way, mw, size, order, fields)
  local radar = data.raw.radar.radar
  local half = 1.5 * size
  local entity =
  {
    type = "electric-energy-interface",
    name = name,
    icons = {{icon = radar.icon, tint = tint}, {icon = mark, scale = 0.25, shift = {-8, -8}, draw_background = true}},
    flags = {"placeable-neutral", "player-creation"},
    minable = {mining_time = 0.5, result = name},
    max_health = 400 * size,
    corpse = "medium-remnants",
    dying_explosion = "medium-explosion",
    collision_box = {{-half + 0.2, -half + 0.2}, {half - 0.2, half - 0.2}},
    selection_box = {{-half, -half}, {half, half}},
    allow_copy_paste = true,
    energy_source =
    {
      type = "electric",
      usage_priority = way == "input" and "secondary-input" or "secondary-output",
      buffer_capacity = (mw * 1000 * shared.link_interval / 60 * 2) .. "kJ"
    },
    animation = dish(tint, size),
    continuous_animation = true,
    impact_category = "metal",
    surface_conditions = {{property = "gravity", min = 0.1}}
  }
  entity.energy_source[way .. "_flow_limit"] = mw .. "MW"
  for key, value in pairs(fields or {}) do entity[key] = value end
  local item = u.copy_item("radar", name, tint, {subgroup = "ds-power-links", order = order, stack_size = 10})
  item.icons = table.deepcopy(entity.icons)
  data:extend({entity, item})
end
local in_space = {{property = "gravity", min = 0, max = 0}}
local station_tint, relay_tint, receiver_tint = {1.00, 0.60, 0.45}, {0.92, 0.96, 1.00}, {0.60, 1.00, 0.65}
link("ds-relay-ground-station", station_tint, base_icons .. "accumulator.png", "input", shared.relay.station_mw, 1, "a1")
link("ds-platform-relay", relay_tint, "__space-age__/graphics/icons/space-platform-foundation.png", "output", shared.relay.relay_mw, 1, "a2",
  {surface_conditions = in_space, fast_replaceable_group = "ds-platform-relay", next_upgrade = "ds-rubidium-platform-relay"})
link("ds-rubidium-platform-relay", {1.00, 0.55, 0.62}, "__space-age__/graphics/icons/space-platform-foundation.png", "output", shared.relay.relay_mw, 1, "a3",
  {surface_conditions = in_space, fast_replaceable_group = "ds-platform-relay"})
link("ds-relay-receiver", receiver_tint, base_icons .. "medium-electric-pole.png", "output", shared.relay.receiver_mw, 1, "a4")

local transmitters = shared.beam.transmitters
link("ds-beam-transmitter", {1.00, 0.88, 0.40}, base_icons .. "accumulator.png", "input", transmitters["ds-beam-transmitter"].mw, 2, "b1",
  {fast_replaceable_group = "ds-beam-transmitter", next_upgrade = "ds-caesium-beam-transmitter"})
link("ds-caesium-beam-transmitter", {0.55, 0.75, 1.00}, base_icons .. "accumulator.png", "input", transmitters["ds-caesium-beam-transmitter"].mw, 2, "b2",
  {fast_replaceable_group = "ds-beam-transmitter"})
link("ds-niobium-beam-transmitter", tints.nb, base_icons .. "accumulator.png", "input", transmitters["ds-niobium-beam-transmitter"].mw, 2, "b3")
link("ds-beam-receiver", {0.45, 1.00, 0.80}, base_icons .. "medium-electric-pole.png", "output", shared.beam.receiver_mw, 2, "b4")

-- Opening a transmitter shows the window of scripts/beams.lua, because this kind of entity has none of its own.
data:extend({{type = "custom-input", name = "ds-open-beam", key_sequence = "", linked_game_control = "open-gui", action = "lua"}})

u.building("ds-relay-ground-station", 10, {I("steel-plate", 50), I("ds-aluminium-plate", 50), I("processing-unit", 20), I("ds-silver", 10), I("copper-cable", 200)})
u.building("ds-relay-receiver", 10, {I("steel-plate", 50), I("ds-aluminium-plate", 50), I("processing-unit", 10), I("copper-cable", 200)})
u.building("ds-platform-relay", 10, {I("low-density-structure", 20), I("ds-aluminium-plate", 50), I("processing-unit", 20), I("copper-cable", 200)})
u.building("ds-rubidium-platform-relay", 10, {I("ds-platform-relay", 1), I("ds-rubidium", 5), I("processing-unit", 20)})
u.building("ds-beam-transmitter", 30, {I("ds-titanium", 100), I("holmium-plate", 100), I("supercapacitor", 50), I("processing-unit", 100), I("concrete", 200)})
-- The sum of their parts would be too heavy for a rocket. Each fills one.
for _, name in pairs({"ds-beam-transmitter", "ds-caesium-beam-transmitter", "ds-niobium-beam-transmitter", "ds-beam-receiver"}) do data.raw.item[name].weight = 1000000 end
u.building("ds-beam-receiver", 30, {I("ds-titanium", 100), I("superconductor", 50), I("processing-unit", 50), I("concrete", 200)})
u.building("ds-caesium-beam-transmitter", 30, {I("ds-beam-transmitter", 1), I("ds-caesium", 2), I("processing-unit", 50)})
u.building("ds-niobium-beam-transmitter", 60, {I("ds-beam-transmitter", 1), I("ds-niobium", 200), I("ds-titanium", 200), I("superconductor", 200), I("quantum-processor", 50)})

------------------------------------------------------------------ cells
local charger_mw, charger_loss = shared.charger.mw, shared.charger.loss
local even = {}
for name in pairs(data.raw.quality) do even[name] = 1 end
local charger = u.machine("assembling-machine-3", "ds-cell-charger", {0.60, 1.00, 0.85}, "ds-cell-charging", charger_mw .. "MW", "z",
{
  -- Nothing may change its speed or its use of power, or a round trip could give back more than went in.
  -- Overclocking, added in overclock.lua, is the one exception, because it can only waste power.
  module_slots = 0, allowed_effects = {}, crafting_speed_quality_multiplier = even, energy_usage_quality_multiplier = even,
  quality_affects_energy_usage = false, quality_affects_module_slots = false,
  effect_receiver = {uses_module_effects = false, uses_beacon_effects = false, uses_surface_effects = false, uses_local_effects = false}
})
charger.energy_source = {type = "electric", usage_priority = "secondary-input", drain = "0W"}
charger.fluid_boxes, charger.fluid_boxes_off_when_no_fluid_recipe = nil, nil
local charger_item = data.raw.item["ds-cell-charger"]
charger_item.subgroup, charger_item.order = "ds-power-cells", "a"
u.building("ds-cell-charger", 6, {I("steel-plate", 40), I("ds-lead-plate", 40), I("advanced-circuit", 20), I("copper-cable", 200)})

local cell_tints = {lead = {0.72, 0.76, 0.86}, nickel = {0.70, 1.00, 0.62}, lithium = {1.00, 0.62, 0.86}}
local battery = data.raw.item.battery.icon
for index, cell in ipairs(shared.cells) do
  local tint = cell_tints[cell.key]
  local empty, full, generator = "ds-" .. cell.key .. "-cell", "ds-charged-" .. cell.key .. "-cell", "ds-" .. cell.key .. "-cell-generator"
  local weight = 1e6 / cell.rocket -- grams; a rocket lifts a tonne
  data:extend(
  {
    {type = "fuel-category", name = empty},
    {
      type = "item", name = empty, icons = {{icon = battery, tint = {tint[1] * 0.6, tint[2] * 0.6, tint[3] * 0.6}}},
      subgroup = "ds-power-cells", order = "b" .. index, stack_size = 50, weight = weight
    },
    {
      type = "item", name = full, icons = {{icon = battery, tint = tint}, {icon = base_icons .. "signal/signal-lightning.png", scale = 0.25, shift = {8, 8}}},
      subgroup = "ds-power-cells", order = "c" .. index, stack_size = 50, weight = weight,
      fuel_categories = {empty}, fuel_value = cell.gj .. "GJ", burnt_result = empty
    }
  })
  u.recipe(full, {"ds-cell-charging"}, cell.gj * 1000 * (1 + charger_loss) / charger_mw, {I(empty, 1)},
    {{type = "item", name = full, amount = 1, independent_probability = 1 - cell.wear, ignored_by_productivity = 1}},
    {allow_productivity = false, allow_quality = false})

  local entity = table.deepcopy(data.raw["burner-generator"]["burner-generator"])
  entity.name = generator
  entity.hidden = nil
  entity.icons, entity.icon = {{icon = entity.icon, tint = tint}, {icon = battery, scale = 0.25, shift = {-8, -8}, draw_background = true}}, nil
  entity.minable = {mining_time = 0.3, result = generator}
  entity.max_power_output = cell.mw .. "MW"
  entity.burner = {type = "burner", fuel_categories = {empty}, effectivity = 1, fuel_inventory_size = 1, burnt_inventory_size = 1}
  entity.fast_replaceable_group = "ds-cell-generator"
  u.tint(entity.animation, tint)
  local item = u.copy_item("burner-generator", generator, tint, {subgroup = "ds-power-cells", order = "d" .. index, stack_size = 20})
  item.hidden = nil
  item.icons = table.deepcopy(entity.icons)
  data:extend({entity, item})
end

local function cell_recipe(name, product, time, ingredients, mark, order)
  local fields = {subgroup = "ds-power-cells", order = order, allow_productivity = false, auto_recycle = mark == nil}
  if mark then fields.icons = u.badge(product, mark) end
  local fluid = false
  for _, ingredient in pairs(ingredients) do fluid = fluid or ingredient.type == "fluid" end
  u.recipe(name, fluid and fluid_crafting or {"crafting"}, time, ingredients, {I(product, 1)}, fields)
end
cell_recipe("ds-lead-cell", "ds-lead-cell", 4, {I("ds-lead-plate", 10), I("steel-plate", 1), F("sulfuric-acid", 40)})
cell_recipe("ds-antimony-lead-cell", "ds-lead-cell", 4, {I("ds-lead-plate", 5), I("ds-antimony", 1), I("steel-plate", 1), F("sulfuric-acid", 40)}, "ds-antimony", "b1z")
cell_recipe("ds-nickel-cell", "ds-nickel-cell", 8, {I("ds-nickel", 5), I("ds-lanthanum", 1), I("steel-plate", 2), I("plastic-bar", 2)})
cell_recipe("ds-cadmium-nickel-cell", "ds-nickel-cell", 8, {I("ds-nickel", 5), I("ds-cadmium", 1), I("steel-plate", 2), I("plastic-bar", 2)}, "ds-cadmium", "b2z")
cell_recipe("ds-lithium-cell", "ds-lithium-cell", 12, {I("lithium", 8), I("ds-cobalt", 8), I("advanced-circuit", 1), I("plastic-bar", 2)})

u.building("ds-lead-cell-generator", 4, {I("steel-plate", 20), I("iron-gear-wheel", 10), I("advanced-circuit", 5), I("copper-cable", 50)})
u.building("ds-nickel-cell-generator", 6, {I("steel-plate", 20), I("ds-nickel", 20), I("advanced-circuit", 10), I("copper-cable", 100)})
u.building("ds-lithium-cell-generator", 8, {I("steel-plate", 40), I("ds-cobalt", 30), I("processing-unit", 10), I("copper-cable", 200)})

------------------------------------------------------------------ technologies
for technology, recipes in pairs(
{
  ["ds-extra-high-voltage"] = {"ds-extra-high-tower", "ds-extra-high-substation", "ds-transformer-ehv"},
  ["ds-ultra-high-voltage"] = {"ds-ultra-high-tower", "ds-ultra-high-substation", "ds-transformer-uhv"},
  ["ds-superconducting-lines"] = {"ds-superconducting-tower", "ds-indium-superconducting-tower", "ds-transformer-sc"}
}) do
  for _, recipe in ipairs(recipes) do u.unlock(technology, recipe) end
end
u.tech("ds-niobium-lines", base .. "electric-energy-distribution-2.png", tints.nb, 3000, 60, "alcspumeyr", {"ds-niobium-refining", "ds-superconducting-lines"},
  {"ds-niobium-tower", "ds-transformer-nb"})

u.tech("ds-platform-power-relay", base .. "radar.png", station_tint, 300, 30, "alcs", {"ds-high-voltage", "space-science-pack", "ds-mix-separation"},
  {"ds-relay-ground-station", "ds-platform-relay", "ds-relay-receiver", "ds-rubidium-platform-relay"})
local beam_tint = {1.00, 0.88, 0.40}
u.tech("ds-power-beam", base .. "radar.png", beam_tint, 1500, 60, "alcsmeg", {"ds-ultra-high-voltage", "ds-platform-power-relay"}, {"ds-beam-transmitter", "ds-beam-receiver"})
u.tech("ds-long-power-beam", base .. "radar.png", {0.55, 0.75, 1.00}, 2000, 60, "alcsmegy", {"ds-power-beam", "cryogenic-science-pack"}, {"ds-caesium-beam-transmitter",
  {type = "nothing", icon = data.raw.planet.aquilo.icon, icon_size = data.raw.planet.aquilo.icon_size, effect_description = {"ds-beam.effect-long"}}})
u.tech("ds-deep-space-power-beam", base .. "radar.png", {0.62, 0.70, 0.95}, 4000, 60, "alcspumegy", {"ds-long-power-beam", "ds-discovery-shattered-planet"},
  {{type = "nothing", icons = u.icon_of("ds-beam-transmitter"), effect_description = {"ds-beam.effect-deep"}}})
u.tech("ds-niobium-power-beam", base .. "radar.png", tints.nb, 4000, 60, "alcspumegyr", {"ds-niobium-lines", "ds-power-beam"}, {"ds-niobium-beam-transmitter"})

u.tech("ds-lead-cells", base .. "battery.png", cell_tints.lead, 150, 30, "alc", {"battery", "ds-high-voltage", "ds-mix-separation"},
  {"ds-cell-charger", "ds-lead-cell", "ds-antimony-lead-cell", "ds-charged-lead-cell", "ds-lead-cell-generator"})
u.tech("ds-nickel-cells", base .. "battery.png", cell_tints.nickel, 500, 60, "alcspueg", {"ds-lead-cells", "advanced-asteroid-processing", "ds-rare-earths"},
  {"ds-nickel-cell", "ds-cadmium-nickel-cell", "ds-charged-nickel-cell", "ds-nickel-cell-generator"})
u.tech("ds-lithium-cells", base .. "battery.png", cell_tints.lithium, 1000, 60, "alcspuegy", {"ds-nickel-cells", "cryogenic-science-pack"},
  {"ds-lithium-cell", "ds-charged-lithium-cell", "ds-lithium-cell-generator"})
