-- ticks: 1300
-- Catalysts come back from a run, but wear out after about a hundred.
local L = require("lib")
local out, mk = L.out, L.mk
local RECIPES = {["ds-palladium-cracking"] = {"ds-palladium", "chemical-plant"}, ["ds-ruthenium-ammonia"] = {"ds-ruthenium", "chemical-plant"}, ["ds-iridium-silicon"] = {"ds-iridium", "ds-electrolyser"}}
local EACH = 30

script.on_init(function()
  game.forces.player.research_all_technologies()
  local wrong = {}
  for name, spec in pairs(RECIPES) do
    for _, product in pairs(prototypes.recipe[name].products) do
      if product.name == spec[1] and not (math.abs(product.independent_probability - 0.99) < 1e-9 and product.ignored_by_productivity == 1) then wrong[#wrong + 1] = name end
    end
  end
  out("each comes back 99 times in 100, and productivity does not multiply it", #wrong == 0, serpent.line(wrong))
  -- No other recipe gives back what it takes only by chance.
  local others = {}
  for name, recipe in pairs(prototypes.recipe) do
    if name:find("^ds%-") and not RECIPES[name] and not name:find("%-recycling$") then
      for _, a in pairs(recipe.ingredients) do for _, b in pairs(recipe.products) do
        if a.name == b.name and (b.independent_probability or 1) < 1 then others[#others + 1] = name end
      end end
    end
  end
  out("only these three", #others == 0, serpent.line(others))
  local s = L.lab(400)
  storage.sets = {}
  local row = 0
  for name, spec in pairs(RECIPES) do
    local set = {catalyst = spec[1], machines = {}, given = 0, recipe = name}
    for i = 1, EACH do
      local m = mk(s, spec[2], i * 6 - 90.5, row * 12 + .5) m.set_recipe(name)
      if i % 2 == 0 then m.get_module_inventory().insert{name = "productivity-module-3", count = 2} end
      set.machines[i] = m
    end
    for i = 0, 10 do mk(s, "ds-ultra-high-substation", i * 18 - 90, row * 12 + 5) end
    storage.sets[#storage.sets + 1] = set row = row + 1
  end
  L.src(s, -94, 9)
end)
-- Machines are wound forward and handed back their catalyst, as an inserter would do.
script.on_nth_tick(2, function(e)
  if e.tick == 0 or e.tick > 1200 then return end
  for _, set in pairs(storage.sets) do
    local recipe = prototypes.recipe[set.recipe]
    for _, m in pairs(set.machines) do
      m.energy = m.electric_buffer_size
      local output = m.get_output_inventory()
      local back = output.get_item_count(set.catalyst)
      output.clear()
      m.clear_fluid_inside()
      if back > 0 then m.insert{name = set.catalyst, count = back} end
      if not m.is_crafting() and m.get_item_count(set.catalyst) == 0 then m.insert{name = set.catalyst, count = 1} set.given = set.given + 1 end
      for _, part in pairs(recipe.ingredients) do
        if part.type == "fluid" then m.insert_fluid{name = part.name, amount = 900} elseif part.name ~= set.catalyst then m.insert{name = part.name, count = part.amount} end
      end
      if m.is_crafting() then m.crafting_progress = 0.9999 end
    end
  end
end)
script.on_nth_tick(1290, function(e)
  if e.tick == 0 then return end
  for _, set in pairs(storage.sets) do
    local runs = 0 for _, m in pairs(set.machines) do runs = runs + m.products_finished end
    local expected = runs * 0.01
    local worn = set.given - EACH
    out(set.catalyst .. " lasts about 100 runs", expected > 40 and math.abs(worn - expected) < 4 * math.sqrt(expected), string.format("%d used up in %d runs, %.0f expected", worn, runs, expected))
  end
  L.done()
end)
