local u = require("prototypes.util")
local shared = require("shared")
local resource_autoplace = require("resource-autoplace")

data:extend(
{
  {type = "item-subgroup", name = "ds-minerals", group = "intermediate-products", order = "a[ds]-a"},
  {type = "item-subgroup", name = "ds-crushed", group = "intermediate-products", order = "a[ds]-b"},
  {type = "item-subgroup", name = "ds-refined", group = "intermediate-products", order = "a[ds]-c"},
  {type = "item-subgroup", name = "ds-ore-recipes", group = "intermediate-products", order = "a[ds]-d"}
})

local function item(name, subgroup, order, fields)
  local prototype = table.deepcopy(data.raw.item[(subgroup == "ds-refined") and "iron-plate" or "iron-ore"])
  prototype.name = name
  prototype.icon = u.icons .. name:sub(4) .. ".png"
  prototype.pictures = nil
  prototype.color_hint = nil
  prototype.subgroup = subgroup
  prototype.order = order
  prototype.stack_size = subgroup == "ds-refined" and 100 or 50
  for key, value in pairs(fields or {}) do prototype[key] = value end
  data:extend({prototype})
end

for index, name in pairs({"magnetite", "hematite", "chalcopyrite", "galena", "bauxite"}) do
  item("ds-" .. name, "ds-minerals", "a" .. index)
  item("ds-crushed-" .. name, "ds-crushed", "a" .. index)
end
item("ds-lead-concentrate", "ds-crushed", "b1")
item("ds-alumina", "ds-crushed", "b2")
item("ds-olivine", "ds-minerals", "b1")

item("ds-lead-plate", "ds-refined", "a1")
item("ds-aluminium-plate", "ds-refined", "a2")
item("ds-silver", "ds-refined", "b1")
item("ds-gold", "ds-refined", "b2")
item("ds-gallium", "ds-refined", "b3")
item("ds-platinum-group-metals", "ds-refined", "b4")
item("ds-magnesium", "ds-refined", "c1")
item("ds-silicon", "ds-refined", "c2")
-- Promethium-147 has a half-life of 2.6 years. In factory time that is one hour in total.
item("ds-promethium-147", "ds-refined", "d1", {spoil_ticks = 60 * 60 * 60, stack_size = 50})

-- Magnetite and chalcopyrite take over the vanilla iron and copper patch sets, so the
-- starting area keeps its guaranteed iron and copper. The other three must be found.
-- Iron, copper and lead patches at the surface are modest; their big deposits lie deep and are placed by
-- scripts/deposits.lua. Bauxite is a surface ore, so its patches stay large.
local resources =
{
  magnetite =
  {
    source = "iron-ore", patch_set = "iron-ore", starting = true, order = "a-a",
    tint = {0.45, 0.47, 0.55}, map_color = {0.30, 0.34, 0.44},
    density = 5, regular = 1.10, start = 1.5, start_density = 2, candidates = 22
  },
  chalcopyrite =
  {
    source = "copper-ore", patch_set = "copper-ore", starting = true, order = "a-c",
    tint = {1, 0.85, 0.35}, map_color = {0.80, 0.62, 0.16},
    density = 4, regular = 1.10, start = 1.2, start_density = 2, candidates = 22
  },
  hematite =
  {
    source = "iron-ore", starting = false, order = "a-b",
    tint = {0.85, 0.35, 0.28}, map_color = {0.60, 0.18, 0.14},
    density = 4, regular = 1.0, region = "(moisture < 0.5)"
  },
  galena =
  {
    source = "iron-ore", starting = false, order = "a-d",
    tint = {0.75, 0.80, 0.95}, map_color = {0.62, 0.68, 0.86},
    density = 3, regular = 1.0, region = "(elevation > 25)"
  },
  bauxite =
  {
    source = "copper-ore", starting = false, order = "a-e",
    tint = {1, 0.62, 0.45}, map_color = {0.90, 0.48, 0.30},
    density = 5, regular = 1.0, region = "(moisture < 0.5)"
  },
  cassiterite =
  {
    source = "iron-ore", starting = false, order = "a-f",
    tint = {0.55, 0.42, 0.34}, map_color = {0.42, 0.30, 0.22},
    density = 3, regular = 0.8, region = "(elevation > 25)"
  }
}

for _, name in pairs({"magnetite", "chalcopyrite", "hematite", "galena", "bauxite", "cassiterite"}) do
  local spec = resources[name]
  local full_name = "ds-" .. name
  local entity = table.deepcopy(data.raw.resource[spec.source])
  entity.name = full_name
  entity.icon = u.icons .. name .. ".png"
  entity.order = "a-b-" .. spec.order
  entity.minable.result = full_name
  entity.map_color = spec.map_color
  entity.mining_visualisation_tint = spec.tint
  entity.factoriopedia_simulation = nil
  u.tint(entity.stages, spec.tint)
  entity.autoplace = resource_autoplace.resource_autoplace_settings
  {
    name = full_name,
    patch_set_name = spec.patch_set or full_name,
    autoplace_control_name = full_name,
    order = "b",
    base_density = spec.density,
    has_starting_area_placement = spec.starting,
    regular_rq_factor_multiplier = spec.regular,
    starting_rq_factor_multiplier = spec.start,
    candidate_spot_count = spec.candidates
  }
  if spec.start_density then
    -- The starting area keeps its full amount; only patches further out are cut.
    entity.autoplace.richness_expression = "(" .. entity.autoplace.richness_expression .. ") * if(distance < 250, " .. spec.start_density .. ", 1)"
  end
  if spec.region then
    entity.autoplace.probability_expression = spec.region .. " * (" .. entity.autoplace.probability_expression .. ")"
  end
  data:extend(
  {
    entity,
    {
      type = "autoplace-control",
      name = full_name,
      localised_name = {"", "[entity=" .. full_name .. "] ", {"entity-name." .. full_name}},
      richness = true,
      order = spec.order,
      category = "resource"
    }
  })

  local gen = data.raw.planet.nauvis.map_gen_settings
  gen.autoplace_controls[full_name] = {}
  gen.autoplace_settings.entity.settings[full_name] = {}
end

-- Deep ore: rich, slow to dig, and out of reach of hand tools and ordinary drills.
data:extend({{type = "resource-category", name = "ds-deep"}})
for _, entry in pairs(shared.deep.weights) do
  local source = data.raw.resource[entry.ore or "ds-" .. entry[1]]
  local deep = table.deepcopy(source)
  deep.name = "ds-deep-" .. entry[1]
  deep.localised_name = {"entity-name.ds-deep", {"entity-name." .. source.name}}
  deep.localised_description = {"entity-description.ds-deep"}
  deep.order = source.order .. "-deep"
  deep.category = "ds-deep"
  deep.autoplace = nil
  deep.minable.mining_time = 2
  deep.highlight = true
  for index, count in pairs(deep.stage_counts) do deep.stage_counts[index] = count * 2 end
  for index, channel in pairs(deep.map_color) do deep.map_color[index] = channel * 0.6 end
  data:extend({deep})
end

local gen = data.raw.planet.nauvis.map_gen_settings
for _, old in pairs({"iron-ore", "copper-ore"}) do
  gen.autoplace_controls[old] = nil
  gen.autoplace_settings.entity.settings[old] = nil
  data.raw.resource[old].autoplace = nil
  -- Kept but hidden: other planet mods may still refer to these controls.
  data.raw["autoplace-control"][old].hidden = true
end

-- Map presets such as Rail World tune iron and copper; carry their settings over.
for _, preset in pairs(data.raw["map-gen-presets"].default) do
  local controls = type(preset) == "table" and preset.basic_settings and preset.basic_settings.autoplace_controls
  if controls then
    for old, new in pairs({["iron-ore"] = {"ds-magnetite", "ds-hematite"}, ["copper-ore"] = {"ds-chalcopyrite", "ds-galena", "ds-bauxite", "ds-cassiterite", "ds-brine"}}) do
      if controls[old] then
        for _, name in pairs(new) do controls[name] = table.deepcopy(controls[old]) end
        controls[old] = nil
      end
    end
  end
end
