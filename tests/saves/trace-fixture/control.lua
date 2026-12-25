-- A game of 0.2.6 with machines that make a chosen trace from residue, continued where nobody can choose any more.
local function out(name, ok, info) log("TEST " .. (ok and "PASS " or "FAIL ") .. name .. " | " .. tostring(info)) end
script.on_init(function()
  local force = game.forces.player
  for _, name in pairs{"ds-trace-recovery", "ds-ore-centrifuging"} do force.technologies[name].research_recursive() end
  local s = game.create_surface("yard", {width = 200, height = 200, default_enable_all_autoplace_controls = false})
  s.generate_with_lab_tiles = true s.request_to_generate_chunks({0, 0}, 3) s.force_generate_chunk_requests()
  local source = s.create_entity{name = "electric-energy-interface", position = {6, 5}, force = "player"}
  source.power_production = 5e7 source.electric_buffer_size = 1e10 source.energy = 1e10
  s.create_entity{name = "substation", position = {6, 0}, force = "player", raise_built = true}
  local function machine(name, x, recipe) local m = s.create_entity{name = name, position = {x, 0.5}, force = "player", raise_built = true} m.set_recipe(recipe) return m end
  storage.metal = machine("ds-ore-centrifuge", 2.5, "ds-trace-titanium") storage.metal.insert{name = "ds-residue", count = 200}
  storage.gas = machine("chemical-plant", -2.5, "ds-trace-helium") storage.gas.insert{name = "ds-residue", count = 100}
  storage.ore = machine("ds-ore-centrifuge", 10.5, "ds-centrifuge-hematite") storage.ore.insert{name = "ds-crushed-hematite", count = 50}
  storage.ore.get_output_inventory().insert{name = "ds-residue", count = 1}
  storage.chest = s.create_entity{name = "steel-chest", position = {14.5, 0.5}, force = "player"} storage.chest.insert{name = "ds-residue", count = 500}
end)
script.on_nth_tick(60, function(e)
  if e.tick == 120 then
    out("0.2.6 runs them", storage.metal.crafting_progress > 0 and storage.gas.crafting_progress > 0, storage.metal.crafting_progress)
    game.server_save("before") log("TEST SAVED")
  end
  if storage.changed and e.tick >= storage.changed + 1500 and not storage.over then
    storage.over = true
    out("the centrifuge goes on, with a random one", storage.metal.products_finished >= 1, storage.metal.products_finished .. " " .. serpent.line(storage.metal.get_output_inventory().get_contents()))
    out("ore is still centrifuged", storage.ore.products_finished > 2, storage.ore.products_finished .. " " .. serpent.line(storage.ore.custom_status) .. (function() for k, v in pairs(defines.entity_status) do if v == storage.ore.status then return k end end end)() .. storage.ore.crafting_progress .. " " .. serpent.line(storage.ore.get_output_inventory().get_contents()) .. serpent.line(storage.ore.get_inventory(2).get_contents()) .. tostring(storage.ore.get_recipe()))
    log("TEST DONE")
  end
end)
script.on_configuration_changed(function(change)
  local moved = change.mod_changes["refractorio"]
  if not moved then return end
  storage.changed = game.tick
  out("opened a save of 0.2.6", moved.old_version == "0.2.6", serpent.line(moved))
  local recipe = storage.metal.get_recipe()
  out("a chosen metal becomes a random element", recipe and recipe.name == "ds-trace" and recipe.enabled, recipe and recipe.name)
  recipe = storage.gas.valid and storage.gas.get_recipe()
  out("a chemical plant for gas stands idle", storage.gas.valid and not recipe, recipe and recipe.name)
  out("stored residue stays", storage.chest.get_inventory(1).get_item_count("ds-residue") == 500, "")
end)
