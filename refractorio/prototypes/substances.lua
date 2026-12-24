-- Items and fluids of the element chemistry, and the ores they start from.
local u = require("prototypes.util")
local shared = require("shared")
local resource_autoplace = require("resource-autoplace")

------------------------------------------------------------------ a tab of its own in the crafting menu
data:extend({{type = "item-group", name = "ds-elements", icon = u.icons .. "elements-tab.png", icon_size = 64, order = "cz[ds]"}})
for index, name in pairs({"ds-mixes", "ds-parts", "ds-element-alkali", "ds-element-earth", "ds-element-transition", "ds-element-post", "ds-element-metalloid",
  "ds-element-nonmetal", "ds-element-noble", "ds-element-lanthanide", "ds-element-actinide", "ds-split", "ds-air", "ds-making", "ds-uses", "ds-irradiation", "ds-trace", "ds-dump", "ds-vent"}) do
  data:extend({{type = "item-subgroup", name = name, group = "ds-elements", order = string.format("%02d", index)}})
end

------------------------------------------------------------------ items and fluids
for _, material in pairs(require("materials")) do
  local icon = u.icons .. material.name:sub(4) .. ".png"
  local color = {material.colour[1] / 255, material.colour[2] / 255, material.colour[3] / 255}
  if material.kind == "fluid" then
    data:extend(
    {
      {
        type = "fluid", name = material.name, icon = icon, subgroup = material.subgroup, order = material.order,
        base_color = color, flow_color = {color[1] * 0.5 + 0.5, color[2] * 0.5 + 0.5, color[3] * 0.5 + 0.5},
        default_temperature = 15, gas_temperature = material.gas and 0 or nil, auto_barrel = true
      }
    })
  else
    local ore = material.subgroup == "ds-minerals" or material.subgroup == "ds-crushed"
    local item = table.deepcopy(data.raw.item[ore and "iron-ore" or "iron-plate"])
    item.name, item.icon = material.name, icon
    item.pictures, item.color_hint, item.random_tint_color = nil, nil, nil
    item.subgroup, item.order = material.subgroup, material.order
    item.stack_size = ore and 50 or 100
    if material.minutes then
      item.spoil_ticks = material.minutes * 60 * 60
      item.spoil_result = material.decays_to
      item.stack_size = 50
    end
    data:extend({item})
  end
end

-- The tab also takes the elements 0.1 had, in their places.
for _, element in pairs(require("elements")) do
  if element.prototype and element.prototype:sub(1, 3) == "ds-" then
    local item = data.raw.item[element.prototype]
    if item then item.subgroup, item.order = "ds-element-" .. element.family, string.format("%03d", element.number) end
  end
end
data.raw.item["ds-platinum-group-metals"].subgroup, data.raw.item["ds-platinum-group-metals"].order = "ds-mixes", "z000"
data.raw.item["ds-promethium-147"].subgroup = "ds-parts"

------------------------------------------------------------------ ores off Nauvis
local function resource(name, tint, map_color, order)
  local entity = table.deepcopy(data.raw.resource["iron-ore"])
  entity.name = "ds-" .. name
  entity.icon = u.icons .. name .. ".png"
  entity.order = "a-b-" .. order
  entity.minable.result = "ds-" .. name
  entity.map_color = map_color
  entity.mining_visualisation_tint = tint
  entity.factoriopedia_simulation = nil
  entity.autoplace = nil
  u.tint(entity.stages, tint)
  data:extend({entity})
  return entity
end

local function control(name, order)
  data:extend({{type = "autoplace-control", name = name, localised_name = {"", "[entity=" .. name .. "] ", {"entity-name." .. name}}, richness = true, order = order, category = "resource"}})
end

-- Vulcanus lays out its ores with its own spots. These follow tungsten's rules on other spots of the lava plains and the ash.
for _, spec in pairs({{"mineral-sand", 912, "ashlands", {0.42, 0.36, 0.44}, {0.36, 0.28, 0.40}, 16000}, {"chromite", 1357, "basalts", {0.40, 0.50, 0.46}, {0.24, 0.40, 0.36}, 8000}}) do
  local name, key = "ds-" .. spec[1], "ds_" .. spec[1]:gsub("-", "_")
  local entity = resource(spec[1], spec[4], spec[5], "v-" .. spec[1])
  control(name, "c-" .. spec[1])
  local dial = "control:" .. name
  data:extend(
  {
    {type = "noise-expression", name = key .. "_size", expression = "slider_rescale(var('" .. dial .. ":size'), 2)"},
    {
      type = "noise-expression", name = key .. "_region",
      expression = "min(1 - vulcanus_starting_circle, vulcanus_place_non_metal_spots(" .. spec[2] .. ", 12, 1, " .. key .. "_size * min(1.2, vulcanus_ore_dist) * 25, var('" .. dial .. ":frequency'), vulcanus_" .. spec[3] .. "_resource_favorability))"
    }
  })
  entity.autoplace =
  {
    control = name, order = "b",
    probability_expression = "(var('" .. dial .. ":size') > 0) * (1000 * ((1 + " .. key .. "_region) * random_penalty_between(0.9, 1, 1) - 1))",
    richness_expression = key .. "_region * random_penalty_between(0.9, 1, 1) * " .. spec[6] .. " * vulcanus_starting_area_multiplier * var('" .. dial .. ":richness') / " .. key .. "_size"
  }
  local gen = data.raw.planet.vulcanus.map_gen_settings
  gen.autoplace_controls[name] = {}
  gen.autoplace_settings.entity.settings[name] = {}
end

-- One ore for each dimension. The gate places them; no planet has them.
resource("columbite", {0.36, 0.38, 0.62}, {0.24, 0.26, 0.56}, "x-1")
resource("zircon", {0.82, 0.52, 0.36}, {0.76, 0.44, 0.28}, "x-2")
resource("thorite", {0.70, 0.46, 0.18}, {0.66, 0.42, 0.10}, "x-3")
resource("plutonium-ore", {0.50, 0.68, 0.42}, {0.40, 0.70, 0.30}, "x-4")

------------------------------------------------------------------ brine wells
local brine = table.deepcopy(data.raw.resource["crude-oil"])
local tint = {0.62, 0.86, 0.80}
brine.name = "ds-brine"
brine.icons = {{icon = u.icons .. "brine.png"}}
brine.icon = nil
brine.minable.results = {{type = "fluid", name = "ds-brine", amount = 10}}
brine.map_color = {0.55, 0.85, 0.80}
brine.factoriopedia_simulation = nil
brine.stateless_visualisation = nil
brine.order = "a-z"
u.tint(brine.stages, tint)
brine.autoplace = resource_autoplace.resource_autoplace_settings
{
  name = "ds-brine", patch_set_name = "ds-brine", autoplace_control_name = "ds-brine", order = "c",
  base_density = 8.2, base_spots_per_km2 = 1.8, random_probability = 1 / 48, random_spot_size_minimum = 1, random_spot_size_maximum = 1,
  additional_richness = 220000, has_starting_area_placement = false, regular_rq_factor_multiplier = 1
}
brine.autoplace.probability_expression = "(moisture < 0.5) * (" .. brine.autoplace.probability_expression .. ")"
data:extend({brine})
control("ds-brine", "a-g")
local gen = data.raw.planet.nauvis.map_gen_settings
gen.autoplace_controls["ds-brine"] = {}
gen.autoplace_settings.entity.settings["ds-brine"] = {}
