local base = "__base__/graphics/technology/"
local space = "__space-age__/graphics/technology/"
local packs =
{
  a = "automation-science-pack", l = "logistic-science-pack", c = "chemical-science-pack", s = "space-science-pack",
  p = "production-science-pack", u = "utility-science-pack", g = "agricultural-science-pack", m = "metallurgic-science-pack",
  e = "electromagnetic-science-pack", y = "cryogenic-science-pack", w = "military-science-pack"
}

local function tech(name, icon, tint, count, time, pack_codes, prerequisites, recipes)
  local ingredients, effects = {}, {}
  for code in pack_codes:gmatch(".") do ingredients[#ingredients + 1] = {packs[code], 1} end
  for _, recipe in pairs(recipes) do effects[#effects + 1] = {type = "unlock-recipe", recipe = recipe} end
  data:extend(
  {
    {
      type = "technology", name = name,
      icons = {{icon = icon, icon_size = 256, tint = tint}},
      prerequisites = prerequisites, effects = effects,
      unit = {count = count, time = time, ingredients = ingredients}
    }
  })
end

local function each(prefix, names)
  local result = {}
  for _, name in pairs(names) do result[#result + 1] = prefix .. name end
  return result
end
local all = {"magnetite", "hematite", "chalcopyrite", "galena", "bauxite"}

local crushing = each("ds-crush-", all)
table.insert(crushing, 1, "ds-jaw-crusher")
table.insert(crushing, "ds-dump-stone")
for _, name in pairs({"magnetite", "hematite", "chalcopyrite", "galena"}) do crushing[#crushing + 1] = "ds-smelt-crushed-" .. name end
tech("ds-ore-crushing", base .. "automation-1.png", {0.85, 0.72, 0.60}, 20, 10, "a", {"automation"}, crushing)

local washing = each("ds-wash-", all)
table.insert(washing, 1, "ds-ore-washer")
for _, name in pairs({"ds-lead-plate", "ds-dump-sulfur", "ds-dump-lead-concentrate", "ds-dump-silver", "ds-dump-gallium"}) do washing[#washing + 1] = name end
tech("ds-ore-washing", base .. "fluid-handling.png", {0.65, 0.85, 1}, 100, 30, "al",
  {"ds-ore-crushing", "fluid-handling", "electric-energy-distribution-1"}, washing)

local spinning = each("ds-centrifuge-", {"chalcopyrite", "galena", "bauxite"})
table.insert(spinning, 1, "ds-ore-centrifuge")
spinning[#spinning + 1] = "ds-gallium-solar-panel"
spinning[#spinning + 1] = "ds-dump-gold"
tech("ds-ore-centrifuging", base .. "uranium-processing.png", {1, 0.82, 0.55}, 150, 30, "alc",
  {"ds-ore-washing", "electric-engine", "chemical-science-pack", "solar-energy", "ds-high-voltage"}, spinning)

tech("ds-electrolysis", base .. "battery.png", {0.85, 0.7, 1}, 100, 30, "alc",
  {"ds-ore-washing", "chemical-science-pack"}, {"ds-electrolyser", "ds-aluminium-plate"})

tech("ds-high-voltage", base .. "electric-energy-distribution-1.png", {1, 0.75, 0.65}, 100, 30, "alc",
  {"electric-energy-distribution-1", "ds-electrolysis"}, {"ds-high-voltage-tower", "ds-transformer-hv"})

-- Opened by scripts/unlocks.lua once the science pack of any other planet is researched.
tech("ds-copper-refining", base .. "uranium-processing.png", {1, 0.9, 0.45}, 300, 30, "alcs",
  {"ds-ore-centrifuging", "ds-electrolysis", "space-science-pack"}, {"ds-refine-copper"})
data.raw.technology["ds-copper-refining"].enabled = false
data.raw.technology["ds-copper-refining"].visible_when_disabled = true

tech("ds-stone-leaching", base .. "sulfur-processing.png", {0.85, 0.8, 0.7}, 200, 30, "alcs",
  {"ds-electrolysis", "sulfur-processing", "space-science-pack"}, {"ds-leach-stone", "ds-aluminium-plate-from-carbon"})

tech("ds-prospecting", base .. "radar.png", {0.65, 1, 0.7}, 100, 30, "al",
  {"radar", "electric-energy-distribution-1", "advanced-circuit", "circuit-network"}, {"ds-prospector-radar", "ds-survey-terminal", "ds-deep-drill"})

data:extend(
{
  {
    type = "technology", name = "ds-autonomous-survey",
    icons = {{icon = base .. "spidertron.png", icon_size = 256, tint = {0.65, 1, 0.7}}},
    prerequisites = {"spidertron", "ds-prospecting"},
    effects = {{type = "nothing", icon = "__base__/graphics/icons/spidertron.png", effect_description = {"ds-message.explore-effect"}}},
    unit = {count = 500, time = 30, ingredients = {{packs.a, 1}, {packs.l, 1}, {packs.c, 1}, {packs.s, 1}}}
  }
})

tech("ds-refrigeration", base .. "logistics-2.png", {0.6, 0.85, 1}, 150, 30, "alc",
  {"ds-electrolysis", "railway"}, {"ds-refrigerated-chest", "ds-refrigerated-wagon"})

tech("ds-cooled-cargo-bay", space .. "space-platform.png", {0.6, 0.85, 1}, 300, 30, "alcs",
  {"ds-refrigeration", "space-science-pack"}, {"ds-cooled-cargo-bay"})

tech("ds-cryogenic-storage", space .. "cryogenic-plant.png", {0.6, 0.75, 1}, 1000, 60, "alcsgy",
  {"ds-refrigeration", "cryogenic-science-pack", "advanced-asteroid-processing", "processing-unit"}, {"ds-cryogenic-vault"})

tech("ds-space-thermal-control", space .. "heating-tower.png", {0.8, 0.9, 1}, 200, 30, "alcs",
  {"space-science-pack", "ds-electrolysis"}, {"ds-electric-heater", "ds-radiator", "ds-improvised-radiator", "heat-pipe"})

tech("ds-olivine-processing", space .. "advanced-asteroid-processing.png", {0.75, 1, 0.6}, 500, 60, "alcspug",
  {"advanced-asteroid-processing", "ds-electrolysis"},
  {"ds-olivine-reduction", "ds-aluminium-plate-from-carbon", "ds-magnesium-low-density-structure", "ds-silicon-solar-panel", "ds-dump-magnesium", "ds-dump-silicon"})
