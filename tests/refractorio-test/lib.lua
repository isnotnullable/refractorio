local L = {}
L.C = defines.wire_connector_id
L.SN = {} for k, v in pairs(defines.entity_status) do L.SN[v] = k end
function L.out(name, ok, info) log("TEST " .. (ok and "PASS " or "FAIL ") .. name .. " | " .. tostring(info)) end
function L.info(text) log("TESTINFO " .. text) end
function L.done() log("TEST DONE") end
function L.mk(s, name, x, y, o)
  o = o or {} o.name = name o.position = {x, y} o.force = o.force or "player" o.raise_built = true
  local e = s.create_entity(o) if not e then L.out("create " .. name, false, x .. "," .. y) end return e
end
function L.src(s, x, y, w) local e = L.mk(s, "electric-energy-interface", x, y) e.power_production = (w or 2e9) / 60 e.electric_buffer_size = 1e10 e.energy = 1e10 return e end
function L.load(s, x, y, w)
  local e = L.mk(s, "electric-energy-interface", x, y)
  e.electric_interface_mode = defines.electric_interface_mode.secondary_input e.power_production = 0 e.power_usage = w / 60 e.electric_buffer_size = w / 60 * 4 return e
end
function L.craft(m, r, times)
  m.set_recipe(r)
  for _, i in pairs(prototypes.recipe[r].ingredients) do
    if i.type == "item" then m.insert{name = i.name, count = math.min(400, i.amount * (times or 20))} else m.set_fluid(1, {name = i.name, amount = 900}) end
  end
end
function L.wire(a, ca, b, cb) return a.get_wire_connector(ca, true).connect_to(b.get_wire_connector(cb, true), false) end
function L.lab(size)
  size = size or 1000
  local s = game.create_surface("lab", {width = size, height = size, default_enable_all_autoplace_controls = false})
  s.generate_with_lab_tiles = true s.always_day = true
  s.request_to_generate_chunks({0, 0}, math.min(8, math.floor(size / 64))) s.force_generate_chunk_requests()
  for _, e in pairs(s.find_entities()) do e.destroy() end
  return s
end
function L.platform(name, location, half)
  half = half or 15
  local p = game.forces.player.create_space_platform{name = name, planet = "nauvis", starter_pack = "space-platform-starter-pack"} p.apply_starter_pack()
  local t = {} for x = -half, half do for y = -half, half do t[#t + 1] = {name = "space-platform-foundation", position = {x, y}} end end p.surface.set_tiles(t)
  p.space_location = location
  return p
end
return L
