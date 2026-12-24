-- What lies beyond the gate is finished but waits for 0.3: the dimensions, their four metals, what needs those metals,
-- and the particle accelerator, whose discoveries sway the dimensions.
-- Everything stays in the game's data, so that saves which already have some of it keep working. It is only hidden and
-- cannot be researched. The hidden startup setting ds-beyond-gate turns it on; the tests use that.
local shared = require("shared")
if shared.beyond then return end

local closed = {}
for name in pairs(shared.beyond_technologies) do
  local technology = data.raw.technology[name]
  technology.hidden, technology.enabled = true, false
end

-- The gate can be built, but nothing can charge it yet.
local bank = data.raw.technology["ds-capacitor-bank"]
for index = #bank.effects, 1, -1 do if bank.effects[index].recipe == "ds-gate-feeder" then table.remove(bank.effects, index) end end
closed["ds-gate-feeder"] = true

-- Recipes that only those technologies open
local open = {}
for name, technology in pairs(data.raw.technology) do
  for _, effect in pairs(technology.effects or {}) do
    if effect.type == "unlock-recipe" then
      if shared.beyond_technologies[name] then closed[effect.recipe] = true else open[effect.recipe] = true end
    end
  end
end
for name in pairs(open) do closed[name] = nil end
for name in pairs(closed) do data.raw.recipe[name].hidden = true end

-- Items that nothing else makes. Vanilla products are never touched.
local made = {}
for name, recipe in pairs(data.raw.recipe) do
  if not closed[name] and not name:find("%-recycling$") and not name:find("barrel") then
    for _, result in pairs(recipe.results or {}) do made[result.name] = true end
  end
end
local gone = {}
local function hide(name)
  if not name:find("^ds%-") or made[name] then return end
  local item = data.raw.item[name]
  if not item then return end
  item.hidden, gone[name] = true, true
  for _, entities in pairs(data.raw) do
    local entity = item.place_result and entities[item.place_result]
    if entity and entity.collision_box then entity.hidden = true end
  end
end
for name in pairs(closed) do for _, result in pairs(data.raw.recipe[name].results or {}) do hide(result.name) end end
for _, ore in pairs(shared.gate.ores) do hide(ore) data.raw.resource[ore].hidden = true end
data.raw.item["ds-depleted-thorium-fuel-cell"].hidden = true
data.raw.container["ds-return-gate"].hidden = true

for _, entities in pairs(data.raw) do
  for _, entity in pairs(entities) do
    if type(entity) == "table" and entity.next_upgrade and gone[entity.next_upgrade] then entity.next_upgrade = nil end
  end
end
