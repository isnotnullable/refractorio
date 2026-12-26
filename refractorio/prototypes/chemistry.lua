-- Recipes and buildings of the element chemistry. Ores that need nothing new are in recipes.lua.
local u = require("prototypes.util")
local shared = require("shared")
local I, F, K, recipe, badge = u.I, u.F, u.K, u.recipe, u.badge

for _, name in pairs({"ds-air-separation", "ds-irradiation", "ds-venting"}) do data:extend({{type = "recipe-category", name = name}}) end

local function making(name, category, time, ingredients, results, product, mark, fields)
  fields = fields or {}
  fields.icons = fields.icons or badge(product, mark)
  if #results > 1 then fields.main_product = fields.main_product or product end
  fields.subgroup = fields.subgroup or "ds-making"
  recipe(name, type(category) == "table" and category or {category}, time, ingredients, results, fields)
end
local function using(name, category, time, ingredients, results, product, mark, fields)
  fields = fields or {}
  fields.subgroup = "ds-uses"
  making(name, category, time, ingredients, results, product, mark, fields)
end

------------------------------------------------------------------ buildings
local pipe_covers = data.raw["assembling-machine"]["chemical-plant"].fluid_boxes[1].pipe_covers
local assembler_pipe = data.raw["assembling-machine"]["oil-refinery"].fluid_boxes[1].pipe_picture
local function box(kind, x, y, direction)
  return
  {
    production_type = kind, volume = 1000, pipe_covers = pipe_covers, pipe_picture = assembler_pipe,
    pipe_connections = {{flow_direction = kind, direction = direction, position = {x, y}}}
  }
end
u.machine("oil-refinery", "ds-air-separator", {0.72, 0.86, 1.00}, "ds-air-separation", "2MW", "e",
{
  fluid_boxes =
  {
    box("input", -1, 2, defines.direction.south), box("output", -2, -2, defines.direction.north), box("output", 0, -2, defines.direction.north),
    box("output", 2, -2, defines.direction.north), box("output", 1, 2, defines.direction.south)
  },
  fluid_boxes_off_when_no_fluid_recipe = false
})
u.machine("chemical-plant", "ds-gas-vent", {0.80, 0.80, 0.76}, "ds-venting", "10kW", "f", {energy_source = {type = "void"}, module_slots = 0, allowed_effects = {}})
u.machine("centrifuge", "ds-irradiation-chamber", {0.62, 1.00, 0.70}, "ds-irradiation", "3MW", "g")
u.machine("assembling-machine-1", "ds-bronze-crusher", {1.00, 0.74, 0.42}, "ds-crushing", "120kW", "a2", {crafting_speed = 1.5})
data.raw["assembling-machine"]["ds-jaw-crusher"].fast_replaceable_group = "ds-crusher"
data.raw["assembling-machine"]["ds-jaw-crusher"].next_upgrade = "ds-bronze-crusher"
data.raw["assembling-machine"]["ds-bronze-crusher"].fast_replaceable_group = "ds-crusher"

-- Galvanised steel does not rust, so it is made longer and thinner.
local zinc_tint = {0.80, 0.90, 1.00}
local pole = u.copy_entity("electric-pole", "medium-electric-pole", "ds-galvanised-pole", zinc_tint, {"pictures"})
pole.maximum_wire_distance = 12
pole.supply_area_distance = 4.5
pole.fast_replaceable_group = "electric-pole"
data.raw["electric-pole"]["medium-electric-pole"].fast_replaceable_group = "electric-pole"
data:extend({pole, u.copy_item("medium-electric-pole", "ds-galvanised-pole", zinc_tint, {order = "a[energy]-b[medium-electric-pole]-z"})})
local pipe = u.copy_entity("pipe-to-ground", "pipe-to-ground", "ds-galvanised-pipe-to-ground", zinc_tint, {"pictures"})
for _, connection in pairs(pipe.fluid_box.pipe_connections) do if connection.max_underground_distance then connection.max_underground_distance = 20 end end
pipe.fast_replaceable_group = data.raw["pipe-to-ground"]["pipe-to-ground"].fast_replaceable_group
data:extend({pipe, u.copy_item("pipe-to-ground", "ds-galvanised-pipe-to-ground", zinc_tint, {order = "a[pipe]-b[pipe-to-ground]-z"})})

local sodium_tint = {1.00, 0.92, 0.62}
local accumulator = u.copy_entity("accumulator", "accumulator", "ds-sodium-accumulator", sodium_tint, {"chargable_graphics"})
accumulator.energy_source.buffer_capacity = "20MJ"
accumulator.energy_source.input_flow_limit = "600kW"
accumulator.energy_source.output_flow_limit = "600kW"
accumulator.fast_replaceable_group = "accumulator"
data.raw.accumulator.accumulator.fast_replaceable_group = "accumulator"
data:extend({accumulator, u.copy_item("accumulator", "ds-sodium-accumulator", sodium_tint, {order = "e[accumulator]-b"})})

u.building("ds-air-separator", 8, {I("steel-plate", 30), I("advanced-circuit", 10), I("ds-aluminium-plate", 20), I("copper-plate", 40), I("pipe", 20)})
u.building("ds-gas-vent", 1, {I("iron-plate", 10), I("pipe", 5)})
u.building("ds-irradiation-chamber", 10, {I("centrifuge", 1), I("ds-lead-plate", 100), I("processing-unit", 20), I("concrete", 100)})
u.building("ds-bronze-crusher", 2, {I("ds-jaw-crusher", 1), I("ds-bronze-bearing", 4), I("steel-plate", 4)})
u.building("ds-galvanised-pole", 0.5, {I("steel-plate", 2), I("iron-stick", 4), I("copper-cable", 2), I("ds-zinc", 1)})
recipe("ds-galvanised-pipe-to-ground", {"crafting"}, 0.5, {I("pipe", 10), I("iron-plate", 5), I("ds-zinc", 2)}, {I("ds-galvanised-pipe-to-ground", 2)}, {auto_recycle = true, allow_productivity = false})
u.building("ds-sodium-accumulator", 10, {I("steel-plate", 4), I("ds-sodium", 10), I("sulfur", 5), I("electronic-circuit", 5)})
recipe("ds-bronze-bearing", {"crafting"}, 1, {I("copper-plate", 2), I("ds-tin-plate", 1)}, {I("ds-bronze-bearing", 2)}, {auto_recycle = true})

------------------------------------------------------------------ new ores
for index, ore in pairs({"mineral-sand", "chromite", "columbite", "zircon", "thorite", "plutonium-ore"}) do
  recipe("ds-crush-" .. ore, {"ds-crushing"}, 1, {I("ds-" .. ore, 2)}, {I("ds-crushed-" .. ore, 2), I("stone", 1, 0.2)},
    {main_product = "ds-crushed-" .. ore, subgroup = "ds-ore-recipes", order = "a6" .. index})
end
making("ds-titanium", "ds-electrolysis", 8, {I("ds-crushed-mineral-sand", 10), I("ds-magnesium", 2), F("ds-chlorine", 20)}, {I("ds-titanium", 4), I("ds-scandium", 1, 0.1)}, "ds-titanium", "ds-magnesium")
making("ds-titanium-from-calcium", "ds-electrolysis", 8, {I("ds-crushed-mineral-sand", 10), I("ds-calcium", 8), F("ds-chlorine", 20)}, {I("ds-titanium", 2), I("ds-scandium", 1, 0.1)}, "ds-titanium", "ds-calcium")
making("ds-chromium", "metallurgy", 8, {I("ds-crushed-chromite", 10), I("carbon", 2)}, {I("ds-chromium", 4)}, "ds-chromium", "ds-crushed-chromite")
making("ds-calcium", "ds-electrolysis", 4, {I("calcite", 5)}, {I("ds-calcium", 2)}, "ds-calcium", "calcite")
making("ds-niobium", "ds-electrolysis", 8, {I("ds-crushed-columbite", 10)}, {I("ds-niobium", 2), I("ds-tantalum", 1, 0.2)}, "ds-niobium", "ds-crushed-columbite")
making("ds-zirconium", "ds-electrolysis", 8, {I("ds-crushed-zircon", 10), I("ds-magnesium", 2), F("ds-chlorine", 20)}, {I("ds-zirconium", 2), I("ds-hafnium", 1, 0.2)}, "ds-zirconium", "ds-crushed-zircon")
making("ds-thorium", "ds-separation", 8, {I("ds-crushed-thorite", 10)}, {I("ds-thorium", 2)}, "ds-thorium", "ds-crushed-thorite")
making("ds-plutonium", "ds-separation", 8, {I("ds-crushed-plutonium-ore", 10)}, {I("ds-plutonium", 2), I("ds-minor-actinides", 1, 0.1)}, "ds-plutonium", "ds-crushed-plutonium-ore")
making("ds-phosphorus", "chemistry", 5, {I("spoilage", 20), I("carbon", 1)}, {I("ds-phosphorus", 1)}, "ds-phosphorus", "spoilage")

------------------------------------------------------------------ brine, water and air
making("ds-salt", "chemistry", 5, {F("ds-brine", 100)}, {I("ds-salt", 5), F("ds-bittern", 20)}, "ds-salt", "ds-brine")
making("ds-sodium", "ds-electrolysis", 4, {I("ds-salt", 2)}, {I("ds-sodium", 1), F("ds-chlorine", 30)}, "ds-sodium", "ds-salt")
making("ds-water-electrolysis", "ds-electrolysis", 5, {F("water", 100)}, {F("ds-hydrogen", 100), F("ds-oxygen", 50)}, "ds-hydrogen", "water", {allow_productivity = false})

local function air(planet, pressure, results, product)
  making("ds-air-" .. planet, "ds-air-separation", 10, {}, results, product, product,
  {
    icons = {{icon = data.raw.planet[planet].icon, icon_size = data.raw.planet[planet].icon_size}, {icon = u.icons .. product:sub(4) .. ".png", scale = 0.3, shift = {8, 8}}},
    subgroup = "ds-air", surface_conditions = {{property = "pressure", min = pressure, max = pressure}}, allow_productivity = false, allow_quality = false
  })
end
air("nauvis", 1000, {F("ds-oxygen", 100), F("ds-argon", 10), F("ds-rare-gas", 5), F("ds-nitrogen", 2)}, "ds-oxygen")
air("gleba", 2000, {F("ds-nitrogen", 200), F("ds-oxygen", 50)}, "ds-nitrogen")
air("aquilo", 300, {F("ds-helium", 50), F("ds-nitrogen", 20)}, "ds-helium")

------------------------------------------------------------------ mixes
-- One recipe for each element of a mix. Every one leaves the same residue.
for mix, split in pairs(shared.splits) do
  local fluid = split.amount
  local gas = mix == "ds-rare-gas"
  for index, part in ipairs(split) do
    local name, amount, chance = part[1], part[2], part[3]
    local result = data.raw.fluid[name] and {type = "fluid", name = name, amount = amount, ignored_by_productivity = amount}
      or {type = "item", name = name, amount = amount, independent_probability = chance, ignored_by_productivity = amount}
    making("ds-split-" .. name:sub(4) .. "-from-" .. mix:sub(4), gas and "ds-air-separation" or fluid and "chemistry" or "ds-separation", 5,
      {fluid and F(mix, fluid) or I(mix, 10)}, {result, {type = "item", name = "ds-residue", amount = 1, independent_probability = 0.1, ignored_by_productivity = 1}}, name, mix,
      {subgroup = "ds-split", order = mix .. index, main_product = name, allow_productivity = false, allow_quality = false,
       localised_name = {"recipe-name.ds-split", {(data.raw.fluid[name] and "fluid-name." or "item-name.") .. name}, {(fluid and "fluid-name." or "item-name.") .. mix}}})
  end
end

-- A great deal of residue holds one rare element for certain, but nobody chooses which.
recipe("ds-trace", {"ds-separation"}, 10, {I("ds-residue", 100)}, u.traces(1 / (shared.trace_chance + shared.rare_trace_chance)),
  {icons = badge("ds-residue", "ds-titanium"), subgroup = "ds-trace", order = "a", allow_productivity = false, allow_quality = false})

------------------------------------------------------------------ byproducts taken along by richer versions of vanilla steps
making("ds-uranium-processing-with-tailings", "centrifuging", 16, {I("uranium-ore", 10)},
  {table.deepcopy(data.raw.recipe["uranium-processing"].results[1]), table.deepcopy(data.raw.recipe["uranium-processing"].results[2]), I("ds-uranium-tailings", 1)}, "uranium-238", "ds-uranium-tailings",
  {icons = badge("ds-uranium-tailings", "uranium-ore")})
making("ds-spent-fuel-separation", "centrifuging", 90, {I("depleted-uranium-fuel-cell", 5)},
  {I("uranium-238", 3), I("ds-fission-products", 2), I("ds-minor-actinides", 1), I("ds-plutonium", 1, 0.05)}, "ds-fission-products", "depleted-uranium-fuel-cell")
making("ds-holmium-solution-with-rare-earths", "chemistry", 50, {I("holmium-ore", 10), I("stone", 5), F("water", 50)},
  {F("holmium-solution", 450), I("ds-heavy-rare-earths", 2)}, "ds-heavy-rare-earths", "holmium-ore")

------------------------------------------------------------------ irradiation chamber
-- Neutrons come from a fuel cell. Without actinium, two of five targets are lost.
for index, spec in pairs({{"ds-curium", "ds-irradiated-curium"}, {"ds-thorium", "ds-protactinium"}, {"ds-bismuth", "ds-polonium"}, {"ds-neptunium", "ds-plutonium-238"}}) do
  local target, product = spec[1], spec[2]
  for _, better in pairs({false, true}) do
    local ingredients = {I(target, 5), I("uranium-fuel-cell", 1)}
    if better then ingredients[3] = I("ds-actinium", 1) end
    making("ds-irradiate-" .. target:sub(4) .. (better and "-with-actinium" or ""), "ds-irradiation", 60, ingredients,
      {I(product, better and 5 or 3), K("depleted-uranium-fuel-cell", 1)}, product, better and "ds-actinium" or target,
      {subgroup = "ds-irradiation", order = index .. (better and "b" or "a"), allow_quality = false,
       localised_name = {better and "recipe-name.ds-irradiate-better" or "recipe-name.ds-irradiate", {"item-name." .. target}}})
  end
end

------------------------------------------------------------------ uses
-- Iron and steel
using("ds-manganese-steel", "ds-electrolysis", 16, {I("iron-plate", 40), I("ds-manganese", 1)}, {I("steel-plate", 10)}, "steel-plate", "ds-manganese")
using("ds-oxygen-steel", "ds-electrolysis", 4, {I("iron-plate", 10), F("ds-oxygen", 20)}, {I("steel-plate", 2)}, "steel-plate", "ds-oxygen")
using("ds-hydrogen-iron", "chemistry", 8, {I("iron-ore", 10), F("ds-hydrogen", 40)}, {I("iron-plate", 11)}, "iron-plate", "ds-hydrogen")
using("ds-clean-slag", "ds-electrolysis", 5, {I("ds-iron-slag", 10), I("ds-calcium", 1)}, {I("iron-ore", 5), I("stone", 5)}, "iron-ore", "ds-iron-slag")
using("ds-calcium-concrete", "crafting-with-fluid", 10, {I("stone-brick", 5), I("ds-calcium", 1), F("water", 100)}, {I("concrete", 15)}, "concrete", "ds-calcium", {allow_productivity = false})
-- Copper, lead, zinc, tin
using("ds-gold-by-mercury", "ds-washing", 5, {I("ds-anode-slime", 10), I("ds-mercury", 1), F("water", 100)}, {{type = "item", name = "ds-gold", amount = 5, ignored_by_productivity = 5}}, "ds-gold", "ds-mercury",
  {allow_productivity = false, allow_quality = false, emissions_multiplier = 5})
using("ds-zinc-by-strontium", "ds-separation", 4, {I("ds-crushed-galena", 10), I("ds-strontium", 1)},
  u.with_traces({I("ds-zinc-concentrate", 3), I("ds-lead-concentrate", 4), I("ds-silver", 1, 0.45), I("ds-flue-dust", 1, 0.3)}), "ds-zinc-concentrate", "ds-strontium",
  {localised_description = {"recipe-description.ds-traces"}})
using("ds-tin-advanced-circuit", {"crafting", "electromagnetics"}, 6, {I("electronic-circuit", 2), I("plastic-bar", 1), I("copper-cable", 3), I("ds-tin-plate", 1)}, {I("advanced-circuit", 1)}, "advanced-circuit", "ds-tin-plate")
using("ds-brass-magazine", "crafting", 6, {I("firearm-magazine", 2), I("copper-plate", 2), I("ds-zinc", 1), I("steel-plate", 1)}, {I("piercing-rounds-magazine", 3)}, "piercing-rounds-magazine", "ds-zinc", {allow_productivity = false})
-- Salt and its relatives
using("ds-chlorine-plastic", {"chemistry", "cryogenics"}, 1, {F("petroleum-gas", 20), F("ds-chlorine", 10), I("coal", 1)}, {I("plastic-bar", 3)}, "plastic-bar", "ds-chlorine")
using("ds-sodium-aluminium", "ds-electrolysis", 4, {I("ds-alumina", 4), I("ds-sodium", 1)}, {I("ds-aluminium-plate", 3)}, "ds-aluminium-plate", "ds-sodium")
using("ds-potassium-explosives", {"chemistry", "cryogenics"}, 4, {I("sulfur", 1), I("ds-potassium", 1), F("water", 10)}, {I("explosives", 3)}, "explosives", "ds-potassium")
using("ds-fluorine-enrichment", "cryogenics", 60, {{type = "item", name = "uranium-235", amount = 40, ignored_by_stats = 40}, I("uranium-238", 5), F("fluorine", 50)},
  {{type = "item", name = "uranium-235", amount = 41, ignored_by_stats = 40, ignored_by_productivity = 40}, {type = "item", name = "uranium-238", amount = 2, ignored_by_productivity = 2}}, "uranium-235", "fluorine")
-- Oil
using("ds-molybdenum-lubricant", "chemistry", 4, {F("heavy-oil", 40), I("ds-molybdenum", 1)}, {F("lubricant", 80)}, "lubricant", "ds-molybdenum")
using("ds-palladium-cracking", {"chemistry", "organic"}, 10, {F("water", 150), F("light-oil", 150), K("ds-palladium", 1)}, {F("petroleum-gas", 150), u.worn("ds-palladium")}, "petroleum-gas", "ds-palladium", {allow_quality = false})
using("ds-ruthenium-ammonia", {"chemistry", "cryogenics"}, 5, {F("ds-nitrogen", 50), F("ds-hydrogen", 150), K("ds-ruthenium", 1)}, {F("ammonia", 100), u.worn("ds-ruthenium")}, "ammonia", "ds-ruthenium", {allow_quality = false})
using("ds-oxygen-oxidizer", "chemistry", 10, {F("ds-oxygen", 100), F("water", 20)}, {F("thruster-oxidizer", 1500)}, "thruster-oxidizer", "ds-oxygen", {surface_conditions = {{property = "gravity", min = 0, max = 0}}})
-- Silicon and chips
using("ds-stone-silicon", "ds-electrolysis", 8, {I("stone", 20), I("coal", 4)}, {I("ds-silicon", 2)}, "ds-silicon", "stone", {subgroup = "ds-making"})
using("ds-chlorine-silicon", "ds-electrolysis", 8, {I("stone", 20), I("coal", 4), F("ds-chlorine", 20)}, {I("ds-silicon", 4)}, "ds-silicon", "ds-chlorine")
using("ds-iridium-silicon", "ds-electrolysis", 40, {I("stone", 100), I("coal", 20), F("ds-chlorine", 100), K("ds-iridium", 1)}, {I("ds-silicon", 30), u.worn("ds-iridium")}, "ds-silicon", "ds-iridium", {allow_quality = false})
using("ds-silicon-processing-unit", {"crafting-with-fluid", "electromagnetics"}, 10, {I("electronic-circuit", 10), I("advanced-circuit", 2), I("ds-silicon", 2), I("ds-gold", 1), F("sulfuric-acid", 5)}, {I("processing-unit", 1)}, "processing-unit", "ds-silicon")
using("ds-neon-processing-unit", "electromagnetics", 20, {I("electronic-circuit", 40), I("advanced-circuit", 4), I("ds-gold", 2), F("sulfuric-acid", 10), F("ds-neon", 20)}, {I("processing-unit", 3)}, "processing-unit", "ds-neon")
using("ds-cerium-quality-module", {"crafting", "electromagnetics"}, 15, {I("electronic-circuit", 3), I("advanced-circuit", 3), I("ds-silver", 1), I("ds-cerium", 1)}, {I("quality-module", 1)}, "quality-module", "ds-cerium", {allow_productivity = false})
using("ds-neodymium-electric-engine", "crafting-with-fluid", 20, {I("engine-unit", 2), I("electronic-circuit", 4), I("ds-neodymium", 1), F("lubricant", 30)}, {I("electric-engine-unit", 3)}, "electric-engine-unit", "ds-neodymium")
using("ds-tantalum-supercapacitor", "electromagnetics", 10, {I("holmium-plate", 2), I("superconductor", 2), I("electronic-circuit", 4), I("battery", 1), I("ds-tantalum", 1), F("electrolyte", 10)}, {I("supercapacitor", 2)}, "supercapacitor", "ds-tantalum", {allow_productivity = false})
using("ds-europium-quantum-processor", "electromagnetics", 30,
  {I("tungsten-carbide", 1), I("processing-unit", 1), I("superconductor", 1), I("carbon-fiber", 1), I("lithium-plate", 2), I("ds-europium", 1), F("fluoroketone-cold", 10)},
  {I("quantum-processor", 2), table.deepcopy(data.raw.recipe["quantum-processor"].results[2])}, "quantum-processor", "ds-europium", {allow_productivity = false, surface_conditions = table.deepcopy(data.raw.recipe["quantum-processor"].surface_conditions)})
-- Life
using("ds-selenium-nutrients", "organic", 2, {I("bioflux", 5), I("ds-selenium", 1)}, {I("nutrients", 60)}, "nutrients", "ds-selenium")
making("ds-fertiliser", "chemistry", 5, {I("ds-phosphorus", 1), F("ds-nitrogen", 50)}, {I("ds-fertiliser", 5)}, "ds-fertiliser", "ds-phosphorus")
using("ds-fertilised-bioflux", "organic", 6, {I("yumako-mash", 15), I("jelly", 12), I("ds-fertiliser", 1)}, {I("bioflux", 6)}, "bioflux", "ds-fertiliser")
using("ds-phosphorus-flamethrower-ammo", "chemistry", 6, {I("steel-plate", 3), I("ds-phosphorus", 1), F("crude-oil", 50)}, {I("flamethrower-ammo", 2)}, "flamethrower-ammo", "ds-phosphorus", {allow_productivity = false})
-- Reactors
using("ds-mixed-fuel-cell", "crafting", 10, {I("iron-plate", 10), I("ds-plutonium", 1), I("uranium-238", 19)}, {I("uranium-fuel-cell", 10)}, "uranium-fuel-cell", "ds-plutonium")

------------------------------------------------------------------ outlets
-- Solids go to the crusher and gases to the vent, so that no byproduct can stop a machine for good.
shared.dumped = {"stone", "sulfur", "ds-lead-concentrate", "ds-silver", "ds-gold", "ds-gallium", "ds-magnesium", "ds-silicon", "ds-zinc-concentrate", "ds-salt", "ds-residue",
  "ds-lead-plate", "uranium-238", "ds-scandium", "ds-tantalum", "ds-hafnium", "ds-plutonium", "ds-nickel", "ds-cobalt", "ds-sodium", "ds-manganese", "lithium", "holmium-plate", "tungsten-plate"}
local listed = {}
for _, name in pairs(shared.dumped) do listed[name] = true end
for mix, split in pairs(shared.splits) do
  if not split.amount then table.insert(shared.dumped, mix) listed[mix] = true end
end
for _, material in pairs(require("materials")) do
  -- Decayed atoms end as something else; whoever has too much of an element can dump that too.
  if material.kind == "item" and material.subgroup:find("^ds%-element") and not listed[material.name] then
    table.insert(shared.dumped, material.name) listed[material.name] = true
  end
end
table.sort(shared.dumped)
for index, item in ipairs(shared.dumped) do
  local layers = u.icon_of(item)
  layers[#layers + 1] = {icon = u.icons .. "dump.png"}
  recipe("ds-dump-" .. item:gsub("^ds%-", ""), {"ds-crushing"}, 2, {I(item, (item == "stone" or item == "sulfur" or item:find("concentrate")) and 20 or 10)}, {},
    {icons = layers, subgroup = "ds-dump", order = string.format("%03d", index), allow_productivity = false, localised_name = {"recipe-name.ds-dump", {"item-name." .. item}}})
end
shared.vented = {"ds-hydrogen", "ds-oxygen", "ds-nitrogen", "ds-helium", "ds-argon", "ds-neon", "ds-krypton", "ds-xenon", "ds-chlorine", "ds-rare-gas", "ds-bittern", "ds-brine", "fluorine"}
for index, gas in ipairs(shared.vented) do
  local layers = u.icon_of(gas)
  layers[#layers + 1] = {icon = u.icons .. "dump.png"}
  recipe("ds-vent-" .. gas:gsub("^ds%-", ""), {"ds-venting"}, 1, {F(gas, 100)}, {},
    {icons = layers, subgroup = "ds-vent", order = string.format("%02d", index), allow_productivity = false, localised_name = {"recipe-name.ds-vent", {"fluid-name." .. gas}}})
end

-- Fluorine cannot be put in barrels in the game, and still cannot: data-final-fixes.lua takes the filling away again.
data.raw.fluid.fluorine.auto_barrel = true

------------------------------------------------------------------ sources inside vanilla recipes
table.insert(data.raw.recipe["advanced-metallic-asteroid-crushing"].results, I("ds-nickel", 2))
local scrap = data.raw.recipe["scrap-recycling"].results
scrap[#scrap + 1] = {type = "item", name = "ds-light-rare-earths", amount = 1, shared_probability = {min = 0.60, max = 0.63}}
scrap[#scrap + 1] = {type = "item", name = "ds-cobalt", amount = 1, shared_probability = {min = 0.63, max = 0.65}}
data.raw.furnace.recycler.result_inventory_size = 14
