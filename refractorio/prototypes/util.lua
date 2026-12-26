local shared = require("shared")
local u = {}

u.icons = "__refractorio__/graphics/icons/"

-- Tint every visible sprite layer of a copied vanilla graphic.
function u.tint(node, tint)
  if type(node) ~= "table" then return end
  if (node.filename or node.filenames or node.stripes) and not (node.draw_as_shadow or node.draw_as_light or node.draw_as_glow) then
    node.tint = tint
  end
  for _, child in pairs(node) do u.tint(child, tint) end
end

-- Copy a vanilla entity together with the item that places it.
function u.copy_entity(kind, source, name, tint, graphics_keys)
  local entity = table.deepcopy(data.raw[kind][source])
  entity.name = name
  entity.icons = {{icon = entity.icon, tint = tint}}
  entity.icon = nil
  entity.minable.result = name
  entity.next_upgrade = nil
  entity.fast_replaceable_group = nil
  entity.factoriopedia_simulation = nil
  for _, key in pairs(graphics_keys or {}) do u.tint(entity[key], tint) end
  return entity
end

function u.copy_item(source, name, tint, fields)
  local item = table.deepcopy(data.raw.item[source] or data.raw["item-with-entity-data"][source])
  item.name = name
  item.icons = {{icon = item.icon, tint = tint}}
  item.icon = nil
  item.pictures = nil
  item.place_result = name
  for key, value in pairs(fields or {}) do item[key] = value end
  return item
end

-- Recipe parts: an item with an optional chance, and a fluid. K marks what a recipe gives back, which no bonus may multiply.
function u.I(name, amount, chance) return {type = "item", name = name, amount = amount, independent_probability = chance} end
function u.F(name, amount) return {type = "fluid", name = name, amount = amount} end
function u.K(name, amount, kind) return {type = kind or "item", name = name, amount = amount, ignored_by_productivity = amount, ignored_by_stats = amount} end
-- A catalyst coming back from a run, which now and then uses it up.
function u.worn(name)
  local part = u.K(name, 1)
  part.independent_probability = 1 - shared.catalyst_wear
  return part
end

-- One rare element at most, drawn by a single roll. `share` stretches the chances: 1 for ore.
function u.traces(share)
  local results, from = {}, 0
  for _, part in ipairs({{shared.traces, shared.trace_chance}, {shared.rare_traces, shared.rare_trace_chance}}) do
    for _, name in ipairs(part[1]) do
      local to = math.min(1, from + part[2] * share / #part[1])
      results[#results + 1] = {type = "item", name = name, amount = 1, shared_probability = {min = from, max = to}, ignored_by_productivity = 1, show_details_in_recipe_tooltip = false}
      from = to
    end
  end
  return results
end
-- Adds them to the results of a recipe that centrifuges ore.
function u.with_traces(results)
  for _, trace in ipairs(u.traces(1)) do results[#results + 1] = trace end
  return results
end

function u.recipe(name, categories, time, ingredients, results, fields)
  local prototype =
  {
    type = "recipe", name = name, categories = categories, energy_required = time,
    ingredients = ingredients, results = results,
    enabled = false, auto_recycle = false, allow_productivity = true
  }
  for key, value in pairs(fields or {}) do prototype[key] = value end
  data:extend({prototype})
end

-- Icon of any item or fluid as a list of layers.
function u.icon_of(name)
  for _, kind in pairs({"item", "fluid", "tool", "ammo", "capsule", "module", "item-with-entity-data", "rail-planner"}) do
    local prototype = data.raw[kind] and data.raw[kind][name]
    if prototype then
      return prototype.icons and table.deepcopy(prototype.icons) or {{icon = prototype.icon, icon_size = prototype.icon_size}}
    end
  end
  error("no icon for " .. name)
end

-- The product's icon with a small badge, so several routes to one product can be told apart.
function u.badge(product, mark)
  local layers = u.icon_of(product)
  for _, layer in pairs(u.icon_of(mark)) do
    layer.scale = 0.25 * 64 / (layer.icon_size or 64)
    layer.shift = {-8, -8}
    layer.draw_background = true
    layers[#layers + 1] = layer
  end
  return layers
end

function u.building(name, time, ingredients, fields)
  fields = fields or {}
  fields.allow_productivity = false
  if fields.auto_recycle == nil then fields.auto_recycle = true end
  u.recipe(name, fields.categories or {"crafting"}, time, ingredients, {u.I(name, 1)}, fields)
end

-- A building that crafts: a tinted copy of an assembling machine with its item.
function u.machine(source, name, tint, categories, energy, order, fields)
  local entity = u.copy_entity("assembling-machine", source, name, tint, {"graphics_set"})
  entity.crafting_categories = type(categories) == "table" and categories or {categories}
  entity.energy_usage = energy
  entity.crafting_speed = 1
  for key, value in pairs(fields or {}) do entity[key] = value end
  data:extend({entity, u.copy_item(source, name, tint, {subgroup = "ds-ore-machines", order = order})})
  return entity
end

u.packs =
{
  a = "automation-science-pack", l = "logistic-science-pack", c = "chemical-science-pack", s = "space-science-pack",
  p = "production-science-pack", u = "utility-science-pack", g = "agricultural-science-pack", m = "metallurgic-science-pack",
  e = "electromagnetic-science-pack", y = "cryogenic-science-pack", w = "military-science-pack", r = "ds-relict-science-pack"
}

-- `icon` is a file with its size, or the name of an item whose icon is used.
function u.tech(name, icon, tint, count, time, pack_codes, prerequisites, recipes, fields)
  local ingredients, effects = {}, {}
  for code in pack_codes:gmatch(".") do ingredients[#ingredients + 1] = {u.packs[code], 1} end
  for _, recipe in pairs(recipes) do effects[#effects + 1] = type(recipe) == "table" and recipe or {type = "unlock-recipe", recipe = recipe} end
  local technology =
  {
    type = "technology", name = name,
    icons = icon:find("/") and {{icon = icon, icon_size = 256, tint = tint}} or u.icon_of(icon),
    prerequisites = prerequisites, effects = effects,
    unit = {count = count, time = time, ingredients = ingredients}
  }
  for key, value in pairs(fields or {}) do technology[key] = value end
  data:extend({technology})
  return technology
end

-- Unlock a recipe with a technology that exists already.
function u.unlock(technology, recipe)
  table.insert(data.raw.technology[technology].effects, {type = "unlock-recipe", recipe = recipe})
end

-- Ore that belongs to a kind of ground. The centres of its patches look for that ground first, and go elsewhere only where a
-- region of the map (1,024 tiles) has none. Cutting away what lies on other ground, as before 0.2.11, left some maps without the ore.
local grounds = {dry = "moisture < 0.5", high = "elevation > 25"}
for ground, test in pairs(grounds) do
  local patches = table.deepcopy(data.raw["noise-function"].resource_autoplace_all_patches)
  patches.name = "ds_patches_" .. ground
  local count
  patches.local_expressions.regular_patches, count = patches.local_expressions.regular_patches:gsub("spot_favorability_expression = 1,", "spot_favorability_expression = " .. test .. ",")
  assert(count == 1, "the game's ore patches have changed")
  data:extend({patches})
end
function u.prefer_ground(patch_set, ground)
  local patches = data.raw["noise-expression"]["default-" .. patch_set .. "-patches"]
  patches.expression = patches.expression:gsub("resource_autoplace_all_patches", "ds_patches_" .. ground)
end

return u
