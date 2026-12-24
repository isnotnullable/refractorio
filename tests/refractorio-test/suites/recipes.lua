-- ticks: 6100
-- Every recipe of the mod, made once in a real machine on a surface that allows it.
local L = require("lib")
local out, mk, src, SN = L.out, L.mk, L.src, L.SN
local materials = require("__refractorio__/materials")
local function surface_for(conditions)
  local want, key = {}, ""
  for _, c in pairs(conditions or {}) do
    want[c.property] = math.max(c.min or -1e9, math.min(c.max or 1e9, prototypes.surface_property[c.property].default_value))
    key = key .. c.property .. want[c.property]
  end
  local all = storage.surfaces
  if not all[key] then
    local s = game.create_surface("lab" .. key, {width = 2000, height = 2000, default_enable_all_autoplace_controls = false})
    s.generate_with_lab_tiles = true s.always_day = true
    for property, value in pairs(want) do s.set_property(property, value) end
    all[key] = {s = s, n = 0}
  end
  return all[key]
end
local function machine_for(recipe)
  local best
  for name, p in pairs(prototypes.entity) do
    if p.type == "assembling-machine" or p.type == "furnace" or p.type == "rocket-silo" then
      for category in pairs(p.crafting_categories) do
        if recipe.has_category(category) and not p.hidden and name ~= "biochamber" and name ~= "captive-biter-spawner"
          and (not best or p.get_crafting_speed() > best.get_crafting_speed() or best.type == "furnace" and p.type ~= "furnace") then
          local boxes = 0 for _, b in pairs(p.fluidbox_prototypes) do if b.production_type == "input" then boxes = boxes + 1 end end
          local fluids = 0 for _, i in pairs(recipe.ingredients) do if i.type == "fluid" then fluids = fluids + 1 end end
          if fluids <= boxes then best = p end
        end
      end
    end
  end
  return best
end
script.on_init(function()
  storage.surfaces, storage.crafts = {}, {}
  game.forces.player.research_all_technologies()
  game.forces.player.technologies["ds-copper-refining"].researched = true
  for name, r in pairs(prototypes.recipe) do
    if name:sub(1, 3) == "ds-" and not name:find("%-recycling$") and not r.hidden then
      local p = machine_for(r)
      if not p then
        if r.has_category("organic") then p = prototypes.entity["biochamber"] else out("a machine for " .. name, false, serpent.line(r.categories)) end
      end
      if p then
        local lab = surface_for(r.surface_conditions)
        local x, y = (lab.n % 20) * 14 - 140, math.floor(lab.n / 20) * 14 - 140
        if p.name == "ds-particle-accelerator" then lab.big = (lab.big or 0) + 1 x, y = lab.big * 20 - 220, 500 else lab.n = lab.n + 1 end
        lab.s.request_to_generate_chunks({x, y}, 1) lab.s.force_generate_chunk_requests()
        local m = mk(lab.s, p.name, x + .5, y + .5)
        if p.name == "ds-particle-accelerator" then -- a line of its own for each
          mk(lab.s, "ds-superconducting-tower", x + 3, y).get_wire_connector(L.C.pole_copper, true).disconnect_all() src(lab.s, x + 3, y + 2)
        else src(lab.s, x + 7, y + 6) mk(lab.s, "substation", x + 7, y + 4) end
        if m then
          if p.type == "furnace" then m.insert{name = r.ingredients[1].name, count = 100}
          else m.set_recipe(r.name)
            for _, i in pairs(r.ingredients) do
              if i.type == "item" then m.insert{name = i.name, count = i.amount * 3} else m.insert_fluid{name = i.name, amount = math.max(900, i.amount), temperature = i.temperature or prototypes.fluid[i.name].default_temperature} end
            end end
          if p.burner_prototype then m.insert{name = "nutrients", count = 50} m.insert{name = "coal", count = 5} end
          storage.crafts[name] = m
        end
      end
    end
  end
  -- Decay: each radioactive item turns into the right next one.
  storage.decay = {}
  local chest = mk(surface_for(nil).s, "steel-chest", -200.5, 0.5) storage.chest = chest
  local slot = 1
  for _, material in pairs(materials) do
    if material.minutes then
      local stack = chest.get_inventory(1)[slot]
      stack.set_stack{name = material.name, count = 7}
      out(material.name .. " decays in " .. material.minutes .. " minutes", stack.spoil_tick - game.tick == material.minutes * 3600, stack.spoil_tick)
      stack.spoil_tick = game.tick + 30
      storage.decay[slot] = material.decays_to
      slot = slot + 1
    end
  end
end)
script.on_event(defines.events.on_tick, function(e)
  if e.tick == 60 then
    for slot, wanted in pairs(storage.decay) do
      local s = storage.chest.get_inventory(1)[slot]
      out("decay gives " .. wanted, s.valid_for_read and s.name == wanted and s.count == 7, s.valid_for_read and s.name)
    end
  end
  -- Large cells take minutes to charge. Machines on a recipe longer than this test skip its middle.
  if e.tick == 3000 then
    for name, m in pairs(storage.crafts) do
      if prototypes.recipe[name].energy > 90 and m.is_crafting() and m.crafting_progress > 0 then m.crafting_progress = math.max(m.crafting_progress, 0.98) end
    end
  end
  if e.tick == 6000 then
    local good, all = 0, 0
    for name, m in pairs(storage.crafts) do
      all = all + 1
      if m.products_finished > 0 then good = good + 1 else out("recipe " .. name, false, m.name .. " " .. (SN[m.status] or "?")) end
    end
    out("every recipe of the mod can be made", good == all, good .. " of " .. all)
    L.done()
  end
end)
