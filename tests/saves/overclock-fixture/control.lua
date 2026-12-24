-- A game of 0.2.2 with machines overclocked by its switch, continued in a version where speed modules do that.
local function out(name, ok, info) log("TEST " .. (ok and "PASS " or "FAIL ") .. name .. " | " .. tostring(info)) end
local names = {"assembling-machine-1", "electric-furnace", "ds-cell-charger", "ds-particle-accelerator", "burner-mining-drill", "lab"}
script.on_init(function()
  local s = game.create_surface("yard", {width = 200, height = 200, default_enable_all_autoplace_controls = false})
  s.generate_with_lab_tiles = true s.request_to_generate_chunks({0, 0}, 3) s.force_generate_chunk_requests()
  storage.machines = {}
  for i, name in ipairs(names) do
    local m = s.create_entity{name = name, position = {i * 12 - 50, 0}, force = "player", raise_built = true}
    remote.call("refractorio", "set_overclock", m, true)
    storage.machines[i] = m
  end
  storage.machines[2].insert{name = "speed-module", count = 1}
end)
script.on_nth_tick(60, function(e)
  if e.tick == 120 then
    local on = 0
    for _, m in pairs(storage.machines) do if m.speed_bonus >= 1 then on = on + 1 end end
    out("0.2.2 overclocks them", on == #names, on)
    game.server_save("before") log("TEST SAVED")
  end
  if storage.changed and e.tick >= storage.changed + 120 and not storage.over then
    storage.over = true
    for i, m in ipairs(storage.machines) do
      local speed, power = i == 2 and 0.2 or 0, i == 2 and 0.6 or 0
      out(m.name .. " is back to normal", math.abs(m.speed_bonus - speed) < 0.001 and math.abs(m.consumption_bonus - power) < 0.001, m.speed_bonus .. " " .. m.consumption_bonus)
    end
    out("no arrows are left", #rendering.get_all_objects("refractorio") == 0, #rendering.get_all_objects("refractorio"))
    log("TEST DONE")
  end
end)
script.on_configuration_changed(function(change)
  local moved = change.mod_changes["refractorio"]
  if not moved then return end
  storage.changed = game.tick
  out("opened a save of 0.2.2", moved.old_version == "0.2.2", serpent.line(moved))
end)
