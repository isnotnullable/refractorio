local old = script.active_mods["deep-systems"] ~= nil
local C = defines.wire_connector_id
local function out(n, ok, i) log("TEST " .. (ok and "PASS " or "FAIL ") .. n .. " | " .. tostring(i)) end
local function mk(s, n, x, y) return s.create_entity{name = n, position = {x, y}, force = "player", raise_built = true} end
local function src(s, x, y) local e = mk(s, "electric-energy-interface", x, y) e.power_production = 5e8 / 60 e.electric_buffer_size = 1e9 e.energy = 1e9 return e end
local function gears(m) m.set_recipe("iron-gear-wheel") m.insert{name = "iron-plate", count = 400} end
script.on_init(function()
  local t = {} storage.t = t
  game.forces.player.research_all_technologies()
  local s = game.create_surface("lab", {width = 400, height = 400, default_enable_all_autoplace_controls = false}) s.generate_with_lab_tiles = true
  s.request_to_generate_chunks({0, 0}, 5) s.force_generate_chunk_requests() for _, e in pairs(s.find_entities()) do e.destroy() end
  t.s = s
  -- a high voltage line: big poles into a substation
  src(s, -100, 2) t.big = {} for i = 0, 3 do t.big[i] = mk(s, "big-electric-pole", -100 + i * 25, 0) end
  t.sub = mk(s, "substation", -10, 0) t.a3 = mk(s, "assembling-machine-3", -6.5, 4.5) gears(t.a3)
  if old then
    -- stopped by the old rules: low-tier machine on high voltage
    src(s, 40, 0) mk(s, "substation", 43, 0) t.a1 = mk(s, "assembling-machine-1", 46.5, 1.5) gears(t.a1)
    src(s, 0, 40) t.l, t.r, t.x = mk(s, "small-electric-pole", 2, 40), mk(s, "medium-electric-pole", 12, 40), mk(s, "ds-transformer-mv", 7, 40)
    t.x.get_wire_connector(C.power_switch_left_copper, true).connect_to(t.l.get_wire_connector(C.pole_copper, true), false)
    t.x.get_wire_connector(C.power_switch_right_copper, true).connect_to(t.r.get_wire_connector(C.pole_copper, true), false)
    t.a2 = mk(s, "assembling-machine-2", 14.5, 41.5) gears(t.a2)
    src(s, 0, 80) mk(s, "medium-electric-pole", 2, 80) t.chest = mk(s, "ds-refrigerated-chest", 3.5, 80.5) t.chest.insert{name = "yumako", count = 50}
    t.wash = mk(s, "ds-ore-washer", 5.5, 83.5)
    t.plain = mk(s, "steel-chest", 60.5, 80.5) t.plain.insert{name = "yumako", count = 50}
    t.held = mk(s, "steel-chest", 62.5, 80.5) t.held.insert{name = "ds-gold", count = 7}
  end
end)
script.on_configuration_changed(function() storage.t.loaded = game.tick end)
script.on_event(defines.events.on_tick, function(e)
  local t = storage.t
  if not t.loaded then
    if e.tick == 700 and old then out("old mod stops the low machine", t.a1.disabled_by_script, "") end
    if e.tick == 720 then game.server_save("before") end
    if e.tick == 780 then log("TEST SAVED") end
    return
  end
  local k = e.tick - t.loaded
  if k == 1 then local m = t.a3 t.n3 = m.products_finished if t.a1 then t.n1, t.n2 = t.a1.products_finished, t.a2.products_finished t.c0 = t.chest.get_inventory(1)[1].spoil_percent t.p0 = t.plain.get_inventory(1)[1].spoil_percent end end
  if k == 1200 then
    local voltage = settings.global["ds-voltage-enabled"].value
    local why = "other" for name, v in pairs(defines.entity_status) do if v == t.a3.status then why = name end end
    out("the high voltage base still runs", t.a3.products_finished > t.n3 + 10, (t.a3.products_finished - t.n3) .. " more, " .. why .. ", " .. t.a3.get_item_count("iron-plate") .. " plates left, tick 1 at " .. t.n3 .. ", network " .. tostring(t.a3.is_connected_to_electric_network()))
    if t.a1 then
      local towers = t.s.find_entities_filtered{name = "ds-high-voltage-tower"}
      out("big poles became towers", #towers == 4 and not t.big[0].valid, #towers)
      out("the line is still one network", #towers == 4 and towers[1].electric_network.id == t.sub.electric_network.id, "")
      out("the stopped machine works again", not t.a1.disabled_by_script and t.a1.products_finished > t.n1 + 5, t.a1.products_finished - t.n1)
      out("the transformer still works", t.a2.products_finished > t.n2 + 5, t.a2.products_finished - t.n2)
      local ratio = (t.chest.get_inventory(1)[1].spoil_percent - t.c0) / (t.plain.get_inventory(1)[1].spoil_percent - t.p0)
      out("the cold chest still cools", ratio < 0.4, string.format("%.2f", ratio))
      out("stored items survive", t.held.valid and t.held.get_item_count("ds-gold") == 7, "")
      out("voltage stays on", voltage, "") out("temperature stays on", settings.global["ds-space-temperature"].value, "")
      out("machines survive", t.wash.valid, "")
      out("copper refining is available", game.forces.player.technologies["ds-copper-refining"].enabled, "")
    else
      out("new rules start switched off", not voltage and not settings.global["ds-space-temperature"].value and not settings.global["ds-radiation"].value, "")
      out("big poles are left alone", t.big[0].valid, "")
    end
    log("TEST DONE")
  end
end)
