local u = require("prototypes.util")

local function I(name, amount, chance)
  return {type = "item", name = name, amount = amount, independent_probability = chance}
end
local function F(name, amount) return {type = "fluid", name = name, amount = amount} end

local function recipe(name, categories, time, ingredients, results, fields)
  local prototype =
  {
    type = "recipe", name = name, categories = categories, energy_required = time,
    ingredients = ingredients, results = results,
    enabled = false, auto_recycle = false, allow_productivity = true
  }
  for key, value in pairs(fields or {}) do prototype[key] = value end
  data:extend({prototype})
end

-- Small badge over the product icon, so several routes to one product can be told apart.
local function icons(product_icon, source_icon)
  return
  {
    {icon = product_icon},
    {icon = source_icon, scale = 0.25, shift = {-8, -8}, draw_background = true}
  }
end
local base_icons = "__base__/graphics/icons/"

-- Per mineral: `crushed` is how much crushed ore one plate or one concentrate costs at every step. Better machines
-- do not save ore; they release more byproducts. Iron has no useful byproduct, so it is never centrifuged.
local minerals =
{
  magnetite    = {order = "1", product = "iron-ore", plate = "iron-plate", raw = 4, crushed = 2.5, plate_icon = base_icons .. "iron-plate.png", icon = base_icons .. "iron-ore.png",
                  wash = {}},
  hematite     = {order = "2", product = "iron-ore", plate = "iron-plate", raw = 3, crushed = 2, plate_icon = base_icons .. "iron-plate.png", icon = base_icons .. "iron-ore.png",
                  wash = {}},
  chalcopyrite = {order = "3", product = "copper-ore", plate = "copper-plate", raw = 4, crushed = 2.5, plate_icon = base_icons .. "copper-plate.png", icon = base_icons .. "copper-ore.png",
                  wash = {I("sulfur", 1, 0.1)}, spin = {I("sulfur", 1, 0.4), I("ds-gold", 1, 0.15)}},
  galena       = {order = "4", product = "ds-lead-concentrate", plate = "ds-lead-plate", raw = 4, crushed = 2.5, plate_icon = u.icons .. "lead-plate.png", icon = u.icons .. "lead-concentrate.png",
                  wash = {I("ds-silver", 1, 0.15)}, spin = {I("ds-silver", 1, 0.45)}},
  bauxite      = {order = "5", product = "ds-alumina", crushed = 2.5, icon = u.icons .. "alumina.png",
                  wash = {I("ds-gallium", 1, 0.05)}, spin = {I("ds-gallium", 1, 0.2)}}
}

for name, m in pairs(minerals) do
  local ore, crushed = "ds-" .. name, "ds-crushed-" .. name
  local ore_icon, crushed_icon = u.icons .. name .. ".png", u.icons .. "crushed-" .. name .. ".png"
  local yield = 10 / m.crushed

  recipe("ds-crush-" .. name, {"ds-crushing"}, 1,
    {I(ore, 2)}, {I(crushed, 2), I("stone", 1, 0.2)},
    {main_product = crushed, subgroup = "ds-ore-recipes", order = "a" .. m.order})

  local wash = {I(m.product, yield), I("stone", 1, 0.5)}
  for _, extra in pairs(m.wash) do wash[#wash + 1] = extra end
  recipe("ds-wash-" .. name, {"ds-washing"}, 4,
    {I(crushed, 10), F("water", 100)}, wash,
    {icons = icons(m.icon, crushed_icon), subgroup = "ds-ore-recipes", order = "b" .. m.order,
     localised_name = {"recipe-name.ds-wash", {"item-name." .. ore}}})

  if m.spin then
    local spin = {I(m.product, yield)}
    for _, extra in pairs(m.spin) do spin[#spin + 1] = extra end
    recipe("ds-centrifuge-" .. name, {"ds-separation"}, 4,
      {I(crushed, 10)}, spin,
      {icons = icons(m.icon, crushed_icon), subgroup = "ds-ore-recipes", order = "c" .. m.order,
       localised_name = {"recipe-name.ds-centrifuge", {"item-name." .. ore}}})
  end

  if m.plate then
    recipe("ds-smelt-raw-" .. name, {"smelting"}, 3.2,
      {I(ore, m.raw)}, {I(m.plate, 1)},
      {enabled = true, icons = icons(m.plate_icon, ore_icon), subgroup = "ds-ore-recipes", order = "d" .. m.order, hide_from_player_crafting = true,
       localised_name = {"recipe-name.ds-smelt", {"item-name." .. ore}}})
    recipe("ds-smelt-crushed-" .. name, {"smelting"}, 6.4,
      {I(crushed, 2 * m.crushed)}, {I(m.plate, 2)},
      {icons = icons(m.plate_icon, crushed_icon), subgroup = "ds-ore-recipes", order = "e" .. m.order, hide_from_player_crafting = true,
       localised_name = {"recipe-name.ds-smelt", {"item-name." .. crushed}}})
  end
end

recipe("ds-lead-plate", {"smelting"}, 3.2, {I("ds-lead-concentrate", 1)}, {I("ds-lead-plate", 1)})
recipe("ds-aluminium-plate", {"ds-electrolysis"}, 4, {I("ds-alumina", 4), I("coal", 1)}, {I("ds-aluminium-plate", 2)})
recipe("ds-aluminium-plate-from-carbon", {"ds-electrolysis"}, 4, {I("ds-alumina", 4), I("carbon", 1)}, {I("ds-aluminium-plate", 2)},
  {icons = icons(u.icons .. "aluminium-plate.png", "__space-age__/graphics/icons/carbon.png")})
recipe("ds-olivine-reduction", {"ds-electrolysis"}, 6, {I("ds-olivine", 4), I("carbon", 1)},
  {I("ds-magnesium", 2), I("ds-silicon", 1), I("iron-ore", 1, 0.5)},
  {icon = u.icons .. "olivine.png", subgroup = "ds-ore-recipes", order = "f1"})

------------------------------------------------------------------ uses for the new elements
recipe("ds-magnesium-low-density-structure", {"crafting"}, 20,
  {I("steel-plate", 2), I("copper-plate", 10), I("plastic-bar", 5), I("ds-magnesium", 4)}, {I("low-density-structure", 1)},
  {icons = icons(base_icons .. "low-density-structure.png", u.icons .. "magnesium.png"), subgroup = "intermediate-product", order = "z[ds]-a"})
recipe("ds-silicon-solar-panel", {"crafting"}, 10,
  {I("steel-plate", 5), I("ds-silicon", 5), I("electronic-circuit", 10)}, {I("solar-panel", 2)},
  {icons = icons(base_icons .. "solar-panel.png", u.icons .. "silicon.png"), subgroup = "energy", order = "z[ds]-a", allow_productivity = false})
recipe("ds-gallium-solar-panel", {"crafting"}, 10,
  {I("steel-plate", 5), I("ds-gallium", 2), I("ds-silver", 2), I("electronic-circuit", 10)}, {I("solar-panel", 2)},
  {icons = icons(base_icons .. "solar-panel.png", u.icons .. "gallium.png"), subgroup = "energy", order = "z[ds]-b", allow_productivity = false})

-- Reactor-made promethium replaces the asteroid chunks, in small amounts.
local science = data.raw.recipe["promethium-science-pack"]
recipe("ds-promethium-science-pack-from-fission", {"cryogenics"}, 5,
  {I("ds-promethium-147", 5), I("quantum-processor", 1), I("biter-egg", 10)}, {I("promethium-science-pack", 10)},
  {icons = icons("__space-age__/graphics/icons/promethium-science-pack.png", u.icons .. "promethium-147.png"),
   subgroup = "science-pack", order = "z[ds]", surface_conditions = table.deepcopy(science.surface_conditions),
   crafting_machine_tint = table.deepcopy(science.crafting_machine_tint)})

-- Costlier versions without Nauvis-only elements, so a rocket can be built on any planet.
recipe("ds-improvised-processing-unit", {"crafting-with-fluid", "electromagnetics"}, 15,
  {I("electronic-circuit", 40), I("advanced-circuit", 4), F("sulfuric-acid", 10)}, {I("processing-unit", 1)},
  {icons = icons(base_icons .. "processing-unit.png", base_icons .. "copper-plate.png"), subgroup = "intermediate-product", order = "z[ds]-b"})
recipe("ds-improvised-low-density-structure", {"crafting"}, 30,
  {I("steel-plate", 5), I("copper-plate", 40), I("plastic-bar", 10)}, {I("low-density-structure", 1)},
  {icons = icons(base_icons .. "low-density-structure.png", base_icons .. "steel-plate.png"), subgroup = "intermediate-product", order = "z[ds]-c"})

recipe("ds-improvised-advanced-circuit", {"crafting", "electromagnetics"}, 12,
  {I("electronic-circuit", 3), I("plastic-bar", 3), I("copper-cable", 8)}, {I("advanced-circuit", 1)},
  {icons = icons(base_icons .. "advanced-circuit.png", base_icons .. "copper-plate.png"), subgroup = "intermediate-product", order = "z[ds]-a"})
recipe("ds-improvised-radiator", {"crafting"}, 4,
  {I("steel-plate", 15), I("copper-plate", 40), I("pipe", 10)}, {I("ds-radiator", 1)},
  {icons = {{icon = base_icons .. "solar-panel.png", tint = {0.92, 0.96, 1.00}}, {icon = base_icons .. "steel-plate.png", scale = 0.25, shift = {-8, -8}, draw_background = true}},
   subgroup = "energy", order = "z[ds]-c", allow_productivity = false})

-- Electrolytic refining of copper leaves its gold behind. It runs at a loss, so bonuses must never apply to the copper.
recipe("ds-refine-copper", {"ds-electrolysis"}, 10,
  {I("copper-plate", 10)}, {I("copper-plate", 8), I("ds-gold", 1, 0.1)},
  {icons = icons(u.icons .. "gold.png", base_icons .. "copper-plate.png"), main_product = "ds-gold", subgroup = "ds-ore-recipes", order = "f2",
   localised_name = {"recipe-name.ds-refine-copper"}, allow_productivity = false, allow_quality = false})

-- Ordinary rock holds a little of everything, so no metal is locked to Nauvis.
recipe("ds-leach-stone", {"chemistry"}, 20,
  {I("stone", 100), F("sulfuric-acid", 50)},
  {I("ds-alumina", 2), I("ds-lead-concentrate", 1), I("ds-silver", 1, 0.1), I("ds-gallium", 1, 0.05)},
  {icons = icons(u.icons .. "alumina.png", base_icons .. "stone.png"), subgroup = "ds-ore-recipes", order = "f3"})

-- An outlet for every byproduct, so that none of them can stop a machine for good.
for index, entry in pairs({{"stone", 20, base_icons .. "stone.png"}, {"sulfur", 20, base_icons .. "sulfur.png"},
  {"ds-lead-concentrate", 20, u.icons .. "lead-concentrate.png"}, {"ds-silver", 10, u.icons .. "silver.png"}, {"ds-gold", 10, u.icons .. "gold.png"},
  {"ds-gallium", 10, u.icons .. "gallium.png"}, {"ds-magnesium", 10, u.icons .. "magnesium.png"}, {"ds-silicon", 10, u.icons .. "silicon.png"}}) do
  local item = entry[1]
  recipe("ds-dump-" .. item:gsub("^ds%-", ""), {"ds-crushing"}, 2, {I(item, entry[2])}, {},
    {icons = {{icon = entry[3]}, {icon = u.icons .. "dump.png"}},
     subgroup = "ds-ore-recipes", order = "z" .. index, allow_productivity = false, localised_name = {"recipe-name.ds-dump", {"item-name." .. item}}})
end

------------------------------------------------------------------ buildings
local function building(name, time, ingredients, fields)
  fields = fields or {}
  fields.allow_productivity = false
  fields.auto_recycle = true
  recipe(name, {"crafting"}, time, ingredients, {I(name, 1)}, fields)
end

building("ds-sampling-kit", 1, {I("wood", 2), I("iron-plate", 2)}, {enabled = true, auto_recycle = false})
building("ds-jaw-crusher", 2, {I("iron-gear-wheel", 8), I("electronic-circuit", 3), I("stone-brick", 5)})
building("ds-ore-washer", 4, {I("steel-plate", 5), I("iron-gear-wheel", 5), I("electronic-circuit", 5), I("pipe", 10)})
building("ds-ore-centrifuge", 6, {I("steel-plate", 20), I("electric-engine-unit", 4), I("advanced-circuit", 10), I("ds-lead-plate", 10)})
building("ds-electrolyser", 6, {I("steel-plate", 15), I("advanced-circuit", 10), I("ds-lead-plate", 20), I("copper-cable", 50)})
building("ds-transformer-mv", 2, {I("steel-plate", 5), I("iron-plate", 10), I("copper-cable", 40)})
building("ds-transformer-hv", 4, {I("steel-plate", 20), I("iron-plate", 20), I("copper-cable", 120)})
building("ds-high-voltage-tower", 1, {I("steel-plate", 5), I("ds-aluminium-plate", 4), I("iron-stick", 8), I("copper-cable", 4)})
building("ds-refrigerated-chest", 2, {I("steel-chest", 1), I("electronic-circuit", 5), I("copper-cable", 10), I("ds-aluminium-plate", 4)})
building("ds-refrigerated-wagon", 4, {I("cargo-wagon", 1), I("electronic-circuit", 10), I("ds-aluminium-plate", 20)})
building("ds-cryogenic-vault", 10, {I("ds-refrigerated-chest", 4), I("storage-tank", 1), I("processing-unit", 10), I("ds-platinum-group-metals", 2)})
building("ds-cooled-cargo-bay", 10, {I("cargo-bay", 1), I("ds-aluminium-plate", 40), I("advanced-circuit", 20), I("pipe", 20)})
building("ds-electric-heater", 4, {I("steel-plate", 20), I("heat-pipe", 5), I("advanced-circuit", 10)})
building("ds-radiator", 2, {I("ds-aluminium-plate", 10), I("copper-plate", 10), I("pipe", 4)})
building("ds-prospector-radar", 2, {I("radar", 1), I("advanced-circuit", 5), I("steel-plate", 10)})
building("ds-survey-terminal", 1, {I("constant-combinator", 1), I("electronic-circuit", 5)})
building("ds-deep-drill", 4, {I("electric-mining-drill", 2), I("steel-plate", 30), I("iron-gear-wheel", 20), I("advanced-circuit", 5), I("pipe", 10)})
