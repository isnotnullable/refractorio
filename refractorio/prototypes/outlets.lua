-- Runs last. The outlet for a byproduct opens with the first technology that makes it, and the endless productivity
-- technologies also cover the new recipes for the same product.
local shared = require("shared")

local function codes(technology) return technology.unit and #technology.unit.ingredients or 0 end

local order = {}
for name, technology in pairs(data.raw.technology) do if technology.effects then order[#order + 1] = name end end
table.sort(order, function(a, b)
  local x, y = codes(data.raw.technology[a]), codes(data.raw.technology[b])
  if x ~= y then return x < y end
  return a < b
end)

local opened = {}
-- A trace can drop from the first ore that is centrifuged, long before anything else makes that element.
for _, list in ipairs({shared.traces, shared.rare_traces}) do
  for _, name in ipairs(list) do
    local outlet = "ds-dump-" .. name:gsub("^ds%-", "")
    if data.raw.recipe[outlet] then
      opened[outlet] = true
      table.insert(data.raw.technology["ds-ore-centrifuging"].effects, {type = "unlock-recipe", recipe = outlet, hidden = true})
    end
  end
end
for _, name in ipairs(order) do
  local effects = data.raw.technology[name].effects
  for index = 1, #effects do
    local recipe = effects[index].type == "unlock-recipe" and data.raw.recipe[effects[index].recipe]
    for _, result in pairs(recipe and recipe.results or {}) do
      for _, prefix in pairs({"ds-dump-", "ds-vent-"}) do
        local outlet = prefix .. result.name:gsub("^ds%-", "")
        if data.raw.recipe[outlet] and not opened[outlet] then
          opened[outlet] = true
          effects[#effects + 1] = {type = "unlock-recipe", recipe = outlet, hidden = true}
        end
      end
    end
  end
end
for _, recipe in pairs(data.raw.recipe) do
  -- What only an asteroid, a barrel or decay gives still needs its outlet.
  if (recipe.name:find("^ds%-dump%-") or recipe.name:find("^ds%-vent%-")) and not opened[recipe.name] then
    table.insert(data.raw.technology["ds-ore-washing"].effects, {type = "unlock-recipe", recipe = recipe.name, hidden = true})
  end
end

for _, technology in pairs(data.raw.technology) do
  local covered, products, change = {}, {}, nil
  for _, effect in pairs(technology.effects or {}) do
    if effect.type == "change-recipe-productivity" then
      covered[effect.recipe], change = true, effect.change
      local recipe = data.raw.recipe[effect.recipe]
      products[recipe.main_product or #recipe.results == 1 and recipe.results[1].name or ""] = true
    end
  end
  if change and technology.name:find("productivity") and not technology.name:find("asteroid") and not technology.name:find("scrap") then
    for name, recipe in pairs(data.raw.recipe) do
      if name:find("^ds%-") and recipe.allow_productivity and not covered[name] and #(recipe.results or {}) == 1 and products[recipe.results[1].name] then
        table.insert(technology.effects, {type = "change-recipe-productivity", recipe = name, change = change})
      end
    end
  end
end
