-- A game of 0.2.7 with radium in a pocket, continued where radium harms.
local function out(name, ok, info) log("TEST " .. (ok and "PASS " or "FAIL ") .. name .. " | " .. tostring(info)) end
script.on_init(function()
  local force = game.forces.player
  force.technologies["uranium-processing"].research_recursive()
  local s = game.create_surface("yard", {width = 200, height = 200, default_enable_all_autoplace_controls = false})
  s.generate_with_lab_tiles = true s.request_to_generate_chunks({0, 0}, 3) s.force_generate_chunk_requests()
  storage.who = s.create_entity{name = "character", position = {0, 0}, force = "player"} storage.who.insert{name = "ds-radium", count = 50}
end)
script.on_nth_tick(60, function(e)
  if e.tick == 120 then game.server_save("before") log("TEST SAVED") end
  if storage.changed and e.tick >= storage.changed + 600 and not storage.over then
    storage.over = true
    out("radium in the pocket radiates", remote.call("refractorio", "radiation_dose", storage.who) > 7, "")
    log("TEST DONE")
  end
end)
script.on_configuration_changed(function(change)
  local moved = change.mod_changes["refractorio"]
  if not moved then return end
  storage.changed = game.tick
  out("opened a save of 0.2.7", moved.old_version == "0.2.7", serpent.line(moved))
  out("radiation is on", settings.global["ds-radiation"].value, "")
  local starts = remote.call("refractorio", "radiation_starts")
  out("but starts two minutes later", starts - game.tick == 7200, starts - game.tick)
  out("the lead-lined chest can be made at once", game.forces.player.recipes["ds-lead-chest"].enabled, "")
end)
