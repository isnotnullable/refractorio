-- A game of 0.2.0 with an open niobium dimension, continued in a version where the gate no longer opens new ones.
local function out(name, ok, info) log("TEST " .. (ok and "PASS " or "FAIL ") .. name .. " | " .. tostring(info)) end
local function call(name, ...) return remote.call("refractorio", "gate_" .. name, ...) end
script.on_init(function()
  local force = game.forces.player
  force.technologies["ds-niobium-refining"].researched = true
  local s = game.create_surface("yard", {width = 200, height = 200, default_enable_all_autoplace_controls = false})
  s.generate_with_lab_tiles = true s.set_property("pressure", 20) s.set_property("gravity", 2)
  s.request_to_generate_chunks({0, 0}, 3) s.force_generate_chunk_requests()
  storage.gate = s.create_entity{name = "ds-gate", position = {0, 0}, force = "player", raise_built = true}
  local function feeder(owner, x)
    local pole = s.create_entity{name = "ds-superconducting-tower", position = {x + 3, 0}, force = owner, raise_built = true}
    local source = s.create_entity{name = "electric-energy-interface", position = {x + 3, 2}, force = owner} source.power_production = 1e8 source.electric_buffer_size = 1e10 source.energy = 1e10
    return s.create_entity{name = "ds-gate-feeder", position = {x + 0.5, 0.5}, force = owner, raise_built = true}
  end
  storage.feeder = feeder("player", 17)
  game.create_force("other")
  s.create_entity{name = "ds-gate", position = {-40, 0}, force = "other", raise_built = true}
  storage.other = feeder("other", -24)
end)
script.on_nth_tick(60, function(e)
  local st = call("state", "player")
  if e.tick == 120 then call("set_bank", "player", 1.3e12) out("0.2.0 opens the gate", call("open", "player"), "") end
  if not storage.saved and st.dims.niobium and st.dims.niobium.ready then
    storage.saved = true
    storage.car = st.dims.niobium.surface.create_entity{name = "car", position = {0, 14}, force = "player"}
    game.server_save("before") log("TEST SAVED")
  end
  if storage.changed and e.tick >= storage.changed + 120 and not storage.over then
    storage.over = true
    out("the open dimension is still there", #st.order == 1 and st.dims.niobium.surface.valid and st.dims.niobium.arrival.valid, "")
    out("its feeder still charges for the crossings", st.feed > 4e9, st.feed)
    out("a gate without a dimension no longer charges", call("state", "other").feed < 1e6 and storage.other.custom_status.label[1] == "ds-gate-status.waits", call("state", "other").feed)
    call("set_bank", "player", 6e12)
    local ok, why = call("open", "player") out("no further one opens", not ok and why[1] == "ds-gate-reason.later", serpent.line(why))
    local home = call("return", storage.car, "player") out("the way home works", home and storage.car.surface == storage.gate.surface, "")
    local back = call("leave", storage.car, "player", "niobium") out("and the way back", back and storage.car.surface == st.dims.niobium.surface, "")
    log("TEST DONE")
  end
end)
script.on_configuration_changed(function(change)
  local moved = change.mod_changes["refractorio"]
  if not moved then return end
  storage.changed = game.tick
  out("opened a save of 0.2.0", moved.old_version == "0.2.0", serpent.line(moved))
  local t = game.forces.player.technologies
  out("what was researched stays", t["ds-niobium-refining"].researched and game.forces.player.recipes["ds-niobium"].enabled, "")
  out("the rest is closed", not t["ds-zirconium-refining"].enabled and not t["ds-niobium-lines"].enabled, "")
end)
