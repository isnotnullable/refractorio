-- A game of 0.2.4 with one discovery made and a second one under way, continued where the accelerator waits for 0.3.
local function out(name, ok, info) log("TEST " .. (ok and "PASS " or "FAIL ") .. name .. " | " .. tostring(info)) end
local function known(key) return game.forces.player.technologies["ds-discovered-" .. key].researched end
script.on_init(function()
  local force = game.forces.player
  force.technologies["ds-particle-accelerator"].researched = true
  force.technologies["ds-discovered-astatine"].researched = true
  game.create_force("other")
  local s = game.create_surface("yard", {width = 200, height = 200, default_enable_all_autoplace_controls = false})
  s.generate_with_lab_tiles = true s.request_to_generate_chunks({0, 0}, 3) s.force_generate_chunk_requests()
  local source = s.create_entity{name = "electric-energy-interface", position = {6, 5}, force = "player"}
  source.power_production = 5e7 source.electric_buffer_size = 1e10 source.energy = 1e10
  s.create_entity{name = "ds-ultra-high-substation", position = {6, 0}, force = "player", raise_built = true}
  local m = s.create_entity{name = "ds-particle-accelerator", position = {0, 0}, force = "player", raise_built = true}
  m.set_recipe("ds-discover-francium") m.insert{name = "ds-gold", count = 40} m.insert_fluid{name = "ds-oxygen", amount = 400}
  storage.machine = m
end)
script.on_nth_tick(60, function(e)
  if e.tick == 120 then
    out("0.2.4 runs it", storage.machine.crafting_progress > 0 and not known("francium"), storage.machine.crafting_progress)
    storage.machine.crafting_progress = 0.9
    game.server_save("before") log("TEST SAVED")
  end
  if storage.changed and e.tick >= storage.changed + 1500 and not storage.over then
    storage.over = true
    out("the run under way still counts", known("francium"), storage.machine.crafting_progress)
    out("what was discovered stays", known("astatine") and remote.call("refractorio", "elements_made", "player").astatine, "")
    log("TEST DONE")
  end
end)
script.on_configuration_changed(function(change)
  local moved = change.mod_changes["refractorio"]
  if not moved then return end
  storage.changed = game.tick
  out("opened a save of 0.2.4", moved.old_version == "0.2.4", serpent.line(moved))
  local name = "ds-particle-accelerator"
  out("what was researched stays", game.forces.player.technologies[name].researched, "")
  out("nobody else can research it", not game.forces.other.technologies[name].enabled and prototypes.technology[name].hidden, "")
end)
