-- The modifiers of a dimension: their odds, the draw, and what they do to a surface.
local gate = require("shared").gate
local modifiers = {}

-- A game without enemies draws none of the modifiers about them.
local function pool(list, enemies)
  local result = {}
  for _, entry in ipairs(list) do if enemies or not entry.enemies then result[#result + 1] = entry end end
  return result
end

local function weights(good, sway)
  local result = {}
  for index, entry in ipairs(good) do
    local weight = 1
    for _, key in pairs(sway or {}) do
      local push = gate.sway_by_key[key]
      if push and push.modifier == entry.name then weight = weight * push.factor end
    end
    result[index] = weight
  end
  return result
end

local function allowed_bad(bad, taken)
  local result = {}
  for _, entry in ipairs(bad) do if not (entry.opposite and taken[entry.opposite]) then result[#result + 1] = entry.name end end
  return result
end

-- The exact chance of every modifier: all orders in which the good ones can be drawn, then the bad ones that remain.
function modifiers.odds(sway, enemies)
  local good, bad = pool(gate.good, enemies), pool(gate.bad, enemies)
  local weight, chance, taken = weights(good, sway), {}, {}
  for _, entry in pairs(good) do chance[entry.name] = 0 end
  for _, entry in pairs(bad) do chance[entry.name] = 0 end
  local total = 0
  for _, value in ipairs(weight) do total = total + value end
  local function draw(left, share, rest)
    if left == 0 then
      for _, entry in ipairs(good) do if taken[entry.name] then chance[entry.name] = chance[entry.name] + share end end
      local open = allowed_bad(bad, taken)
      for _, name in ipairs(open) do chance[name] = chance[name] + share * gate.bad_count / #open end
      return
    end
    for index, entry in ipairs(good) do
      if not taken[entry.name] then
        taken[entry.name] = true
        draw(left - 1, share * weight[index] / rest, rest - weight[index])
        taken[entry.name] = nil
      end
    end
  end
  draw(gate.good_count, 1, total)
  return chance
end

function modifiers.roll(sway, enemies)
  local good, bad = pool(gate.good, enemies), pool(gate.bad, enemies)
  local weight, taken, result = weights(good, sway), {}, {good = {}, bad = {}}
  for _ = 1, gate.good_count do
    local total = 0
    for index, entry in ipairs(good) do if not taken[entry.name] then total = total + weight[index] end end
    local mark, chosen = math.random() * total, nil
    for index, entry in ipairs(good) do
      if not taken[entry.name] then
        chosen = entry.name
        mark = mark - weight[index]
        if mark < 0 then break end
      end
    end
    taken[chosen] = true
    result.good[#result.good + 1] = chosen
  end
  local open = allowed_bad(bad, taken)
  for _ = 1, gate.bad_count do result.bad[#result.bad + 1] = table.remove(open, math.random(#open)) end
  return result
end

-- All names of a roll joined into one set of values.
function modifiers.sum(names)
  local sum = {ore = 1, element = 1, solar = 1, nests = {1, 1}, evolution = gate.evolution, effect = {}}
  for _, name in ipairs(names) do
    local entry = gate.modifiers[name]
    sum.ore = sum.ore * (entry.ore or 1)
    sum.element = sum.element * (entry.element or 1)
    sum.solar = sum.solar * (entry.solar or 1)
    sum.nests = entry.nests or sum.nests
    sum.day = entry.day or sum.day
    sum.evolution = entry.evolution or sum.evolution
    for key, value in pairs(entry.effect or {}) do sum.effect[key] = (sum.effect[key] or 0) + value end
  end
  return sum
end

function modifiers.line(name) return {"ds-gate-modifier." .. name, gate.modifiers[name].text or ""} end

return modifiers
