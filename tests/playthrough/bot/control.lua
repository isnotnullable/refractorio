-- A scripted player. It plays on a real map by the game's own rules and logs how far it gets and what holds it up.
--
-- Real: ore patches, drills, machines, recipes, power plants, voltage, overload, labs, research, hand crafting time.
-- Simplified: belts and pipes. Whatever a machine makes goes to one shared stock per planet, and machines are served
-- from that stock once a second. Every machine still costs two inserters and some belt. Biters are off.
-- The player does one thing at a time: walk, build, wait for materials, or mine by hand. Hand crafting runs beside it.
--
-- Everything lives in local variables, because a benchmark run is never saved.
local CFG = require("config")
local util = require("lib")
local F, W, N            -- force, all worlds, Nauvis
local R, E, I            -- prototypes
local MOD = script.active_mods["refractorio"] ~= nil
local now = 0
local minutes = function() return string.format("%d:%02d", math.floor(now / 216000), math.floor(now / 3600) % 60) end
local function say(kind, text) log("PT " .. now .. " " .. minutes() .. " " .. kind .. " " .. text) end

------------------------------------------------------------------ voltage, as a player reads it in the tooltips
local POLE = MOD and {"small-electric-pole", "medium-electric-pole", "substation"} or {"small-electric-pole"}
local LONG = MOD and {"small-electric-pole", "big-electric-pole", "ds-high-voltage-tower"} or {"small-electric-pole"}
local CAP = MOD and {10e6, 50e6, 200e6} or {1e12}
local NEED = {["assembling-machine-1"] = 1, ["ds-jaw-crusher"] = 1, ["ds-bronze-crusher"] = 1, ["electric-mining-drill"] = 1, pumpjack = 1, lab = 1,
  ["assembling-machine-3"] = 3, centrifuge = 3, ["ds-ore-centrifuge"] = 3, beacon = 3, ["ds-chemical-plant-3"] = 3}
local function tier_of(machine)
  if not MOD then return 1 end
  return NEED[machine] or 2
end
-- Machines the player never picks: dearer versions that a first playthrough skips.
local SKIP = {["assembling-machine-3"] = true, ["ds-chemical-plant-2"] = true, ["ds-chemical-plant-3"] = true, ["ds-particle-accelerator"] = true,
  ["steel-furnace"] = false, ["electric-furnace"] = true, recycler = true}

------------------------------------------------------------------ recipes
local info = {}          -- recipe name -> {time, ins, outs, cats}
local by_product = {}    -- item -> list of recipe names
local machines_for = {}  -- category -> list of {name, speed}
local function read_prototypes()
  for name, r in pairs(R) do
    if not r.parameter and not name:find("%-recycling$") and not name:find("barrel") and not name:find("^parameter") and not name:find("ds%-gate") then
      local rec = {name = name, time = r.energy, ins = {}, outs = {}, cats = r.categories, main = r.main_product and r.main_product.name, fluid = false, cond = r.surface_conditions}
      for _, i in pairs(r.ingredients) do rec.ins[i.name] = (rec.ins[i.name] or 0) + i.amount if i.type == "fluid" then rec.fluid = true end end
      for _, p in pairs(r.products) do
        if p.type == "fluid" then rec.fluid = true end
        if p.name then
          local share = p.shared_probability and (p.shared_probability.max - p.shared_probability.min) or 1
          local amount = (p.amount or ((p.amount_min + p.amount_max) / 2)) * (p.independent_probability or p.probability or 1) * share
          rec.outs[p.name] = (rec.outs[p.name] or 0) + amount
        end
      end
      info[name] = rec
      for item, amount in pairs(rec.outs) do
        if amount - (rec.ins[item] or 0) > 0.004 then by_product[item] = by_product[item] or {} table.insert(by_product[item], name) end
      end
    end
  end
  for name, e in pairs(E) do
    if (e.type == "assembling-machine" or e.type == "furnace" or e.type == "rocket-silo") and not SKIP[name] and not e.hidden and (name:sub(1, 3) ~= "ds-" or I[name]) then
      for cat in pairs(e.crafting_categories) do
        machines_for[cat] = machines_for[cat] or {}
        table.insert(machines_for[cat], {name = name, speed = e.get_crafting_speed(), burner = e.burner_prototype ~= nil, fixed = e.fixed_recipe, w = e.get_max_energy_usage() * 60, cond = e.surface_conditions})
      end
    end
  end
  for _, list in pairs(machines_for) do table.sort(list, function(a, b) if a.speed ~= b.speed then return a.speed > b.speed end return a.name < b.name end) end
end
local by_hand_item
local function by_hand(rec)
  if rec.fluid then return false end
  for _, c in pairs(rec.cats) do if E.character.crafting_categories[c] then return true end end
  return false
end
function by_hand_item(item)
  for _, r in pairs(by_product[item] or {}) do
    if F.recipes[r].enabled and by_hand(info[r]) then
      local ok = true
      for i in pairs(info[r].ins) do if (N.made[i] or 0) < 50 and not N.raw[i] then ok = false end end
      if ok then return true end
    end
  end
  return false
end
local function fits(conditions, w)
  for _, c in pairs(conditions or {}) do
    local v = w.s.get_property(c.property)
    if v < c.min or v > c.max then return false end
  end
  return true
end
local function can_build(name)   -- is a recipe for this item open, or do we have one
  if (N.pool[name] or 0) > 0 then return true end
  for _, r in pairs(by_product[name] or {}) do if F.recipes[r] and F.recipes[r].enabled then return true end end
  return false
end
local function top_tier()
  local best = 0
  for t, pole in ipairs(POLE) do if can_build(pole) and can_build("boiler") and can_build("steam-engine") then best = t end end
  return best
end
local line_rate
-- A dearer machine is worth it once everything it is made of has been made in some number.
local settled = {}
local function affordable(name)
  if settled[name] or (N.pool[name] or 0) > 0 then return true end
  for _, r in pairs(by_product[name] or {}) do
    if F.recipes[r].enabled then
      local ok = true
      for i, a in pairs(info[r].ins) do if not by_hand_item(i) and (N.made[i] or 0) < 20 * a then ok = false end end
      if ok then settled[name] = true return true end
    end
  end
  return false
end
local function machine_for(rec, w)
  local top = top_tier()
  local list = {}
  for _, cat in pairs(rec.cats) do
    for _, m in ipairs(machines_for[cat] or {}) do
      if m.fixed and m.fixed ~= rec.name then goto next end
      -- Steel furnaces only once steel is no longer precious.
      if m.name == "steel-furnace" and line_rate(w, "steel-plate") < 0.25 then goto next end
      if (m.burner or top >= tier_of(m.name)) and can_build(m.name) and fits(m.cond, w) then list[#list + 1] = m end
      ::next::
    end
  end
  for _, m in ipairs(list) do if affordable(m.name) then return m end end
  return list[#list]
end

------------------------------------------------------------------ worlds and their stock
local FLOOR = {["iron-plate"] = 200, ["copper-plate"] = 200, coal = 200, stone = 100}
local function new_world(surface)
  local w = {s = surface, name = surface.name, pool = {}, lines = {}, districts = {}, raw = {}, best = {}, cost = {}, need = {}, runs = {},
    boost = {}, outposts = {}, tanks = {}, areas = {}, made = {}, sinks = {}, extra = {}, surplus = {}, held = {}, held_for = {}, home = {x = 0, y = 0}}
  W[surface.name] = w
  return w
end
local function is_fluid(name) return prototypes.fluid[name] ~= nil end
local function cap(w, name)
  if is_fluid(name) then return 25000 * (1 + (w.tanks[name] or 0)) end
  return math.max(FLOOR[name] or 60, (w.need[name] or 0) * 150, (w.extra[name] or 0) * 1.2)
end
local function add(w, name, count) w.pool[name] = (w.pool[name] or 0) + count w.made[name] = (w.made[name] or 0) + count end
local function take(w, name, count) w.pool[name] = (w.pool[name] or 0) - count end

------------------------------------------------------------------ which recipe to use, by cost
local function usable(w, name)
  local r = F.recipes[name]
  if not r or not r.enabled or r.hidden then return nil end
  local rec = info[name]
  if not fits(rec.cond, w) then return nil end
  local m = machine_for(rec, w)
  if m then return rec, m end
  if by_hand(rec) then return rec, {name = "hand", speed = 0.25, w = 0} end
end
local function price(w)
  local cost, best = {}, {}
  for item, raw in pairs(w.raw) do cost[item] = raw end
  local open = {}
  for name in pairs(info) do
    if not name:find("^ds%-dump") and not name:find("^ds%-vent") then
      local rec, m = usable(w, name)
      if rec then open[#open + 1] = {rec, m} end
    end
  end
  table.sort(open, function(a, b) return a[1].name < b[1].name end)
  for _ = 1, 25 do
    local changed = false
    for _, pair in ipairs(open) do
      local rec, m = pair[1], pair[2]
      local sum = rec.time / m.speed * (0.02 + m.w / 4e6)
      for i, a in pairs(rec.ins) do
        if not cost[i] then sum = nil break end
        sum = sum + cost[i] * a
      end
      if sum then
        for o, a in pairs(rec.outs) do
          local net = a - (rec.ins[o] or 0)
          if net > 0.004 and not w.raw[o] then
            local c = sum / net
            if not cost[o] or c < cost[o] * 0.98 then cost[o] = c best[o] = rec.name changed = true end
          end
        end
      end
    end
    if not changed then break end
  end
  -- Lines that stand are kept unless the new recipe is a good deal better.
  for item, name in pairs(best) do
    local old = w.best[item]
    if old and old ~= name and w.lines[old] then
      local rec, m = usable(w, old)
      if rec then
        local now = rec.time / m.speed * (0.02 + m.w / 4e6)
        for i, a in pairs(rec.ins) do now = now + (cost[i] or 99) * a end
        if cost[item] > now / rec.outs[item] * 0.75 then best[item] = old end
      end
    end
  end
  if CFG.verbose then for item, name in pairs(best) do if w.best[item] and w.best[item] ~= name then say("recipe", item .. " now by " .. name .. ", before by " .. w.best[item]) end end end
  w.best, w.cost = best, cost
end

------------------------------------------------------------------ districts: one electric network each, with its own steam plant
local ZONE = {{126, 14 * 2 + 8 * 6}, {126, 14 * 2 + 12 * 8}, {126, 14 * 6 + 18 * 4}}
local function overlaps(w, a) for _, b in pairs(w.areas) do if a[1] < b[3] and b[1] < a[3] and a[2] < b[4] and b[2] < a[4] then return true end end end
local function find_area(w, width, height)
  local best, best_d
  for r = 0, 14 do
    for gx = -r, r do for gy = -r, r do
      if math.max(math.abs(gx), math.abs(gy)) == r then
        local x, y = w.home.x + gx * 32 - math.floor(width / 2), w.home.y + gy * 32 - math.floor(height / 2)
        local a = {x, y, x + width, y + height}
        local d = (gx * gx + gy * gy)
        if (not best_d or d < best_d) and not overlaps(w, a) then
          if w.s.count_entities_filtered{type = "resource", area = {{x, y}, {x + width, y + height}}, limit = 1} == 0 then best, best_d = a, d end
        end
      end
    end end
    if best and r * r > best_d then break end
  end
  return best
end
local function clear_area(w, a)
  local s = w.s
  s.request_to_generate_chunks({(a[1] + a[3]) / 2, (a[2] + a[4]) / 2}, 4) s.force_generate_chunk_requests()
  local tiles, base = {}, w.floor
  for x = a[1], a[3] - 1 do for y = a[2], a[4] - 1 do
    if s.get_tile(x, y).collides_with("player") or w.always_floor then tiles[#tiles + 1] = {name = base, position = {x, y}} end
  end end
  s.set_tiles(tiles)
  for _, e in pairs(s.find_entities_filtered{area = {{a[1], a[2]}, {a[3], a[4]}}}) do
    if e.type ~= "resource" and e.type ~= "character" and e.force.name ~= "player" then e.destroy() end
  end
  return #tiles
end
local ids = 0
local function put(w, name, x, y, dir, recipe)
  local e = w.s.create_entity{name = name, position = {x, y}, direction = dir or defines.direction.north, force = F, raise_built = true, recipe = recipe}
  if e and CFG.biters then e.destructible = false end
  if not e then error("could not place " .. name .. " at " .. x .. "," .. y .. " on " .. w.name) end
  return e
end
local COPPER = defines.wire_connector_id.pole_copper
local function pole(d, name, x, y)
  local e = put(d.w, name, x, y)
  d.poles[#d.poles + 1] = e
  d.mine[e.unit_number] = true
  -- A player would not join two networks that each carry what they can.
  local c = e.get_wire_connector(COPPER, true)
  for _, link in pairs(c.connections) do
    local o = link.target.owner
    if o.unit_number and not d.mine[o.unit_number] then c.disconnect_from(link.target) end
  end
  return e
end
local function reach(a, b) return math.min(E[a].get_max_wire_distance(), E[b].get_max_wire_distance()) end
-- Lay a line of poles until the new pole hangs on the district's network. Returns how many poles it took.
local function join(d, e, dry)
  local best, bd
  local net = d.root.electric_network_id
  if e.electric_network_id == net then return 0 end
  for _, p in pairs(d.poles) do
    if p.valid and p ~= e and p.electric_network_id == net then
      local q = (p.position.x - e.position.x) ^ 2 + (p.position.y - e.position.y) ^ 2
      if not bd or q < bd then best, bd = p, q end
    end
  end
  if not best then return 0 end
  local long = LONG[d.tier]
  if not can_build(long) then long = POLE[d.tier] end
  if not MOD and can_build("big-electric-pole") then long = "big-electric-pole" end
  local dist, last, used = math.sqrt(bd), best, 0
  local a, b = best.position, e.position
  local step = E[long].get_max_wire_distance() - 1.5
  local at, first = math.min(reach(long, best.name) - 1.5, step), true
  while e.electric_network_id ~= net and used < 400 do
    if first and dist <= reach(best.name, e.name) then
      e.get_wire_connector(COPPER, true).connect_to(best.get_wire_connector(COPPER, true), false)
      break
    end
    first = false
    local t = math.min(1, at / dist)
    local px, py = a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t
    local spot = d.w.s.find_non_colliding_position(long, {px, py}, 6, 0.5)
    if not spot then d.w.s.set_tiles{{name = d.w.floor, position = {px, py}}, {name = d.w.floor, position = {px + 1, py}}, {name = d.w.floor, position = {px, py + 1}}, {name = d.w.floor, position = {px + 1, py + 1}}} spot = {x = px, y = py} end
    local p = pole(d, long, spot.x, spot.y)
    used = used + 1
    if p.electric_network_id ~= last.electric_network_id then p.get_wire_connector(COPPER, true).connect_to(last.get_wire_connector(COPPER, true), false) end
    last = p
    if t >= 1 or math.sqrt((b.x - spot.x) ^ 2 + (b.y - spot.y) ^ 2) <= reach(long, e.name) then
      e.get_wire_connector(COPPER, true).connect_to(p.get_wire_connector(COPPER, true), false)
      break
    end
    at = at + math.min(step, math.max(2, dist - at))
  end
  return used, long
end
local function new_district(w, tier)
  local size = ZONE[tier]
  if not MOD then size = {126, 14 * 6 + 24 * 6} end
  local a = find_area(w, size[1], size[2])
  if not a then error("no room for a district on " .. w.name) end
  w.areas[#w.areas + 1] = a
  local filled = clear_area(w, a)
  ids = ids + 1
  local d = {id = ids, w = w, tier = tier, cap = CAP[tier], a = a, gens = 0, load = 0, poles = {}, mine = {}, used = 0, extra_y = 0,
    genrows = MOD and ({2, 2, 6})[tier] or 6}
  d.slots = MOD and ({20 * 8, 15 * 12, 7 * 4 * 8})[tier] or 20 * 24
  -- LV and MV have room for 2 rows of 30 generators, HV for 6 rows of 28. HV's plant tops out at 196 MW, below its limit.
  w.districts[#w.districts + 1] = d
  say("district", "new network " .. d.id .. " on " .. w.name .. ", voltage tier " .. tier .. ", " .. filled .. " tiles of water filled")
  return d
end
local function district_pole(d, x, y, big)
  local e = pole(d, POLE[d.tier], x, y)
  if not d.root then d.root = e else local n, long = join(d, e) d.lines = (d.lines or 0) + n end
  return e
end
local function gen_place(d, n) -- column and row of generator n (from 0)
  local x0, y0 = d.a[1], d.a[2]
  if d.tier == 3 then
    local per = 28
    local row, col = math.floor(n / per), n % per
    local group, k = math.floor(col / 4), col % 4
    return x0 + group * 18 + ({2.5, 5.5, 12.5, 15.5})[k + 1], y0 + row * 14 + 12, x0 + group * 18 + 9, y0 + row * 14 + 6, k == 0
  end
  local row, col = math.floor(n / 30), n % 30
  return x0 + col * 4 + 2.5, y0 + row * 14 + 12, x0 + col * 4 + 4.5, y0 + row * 14 + 6.5, true
end
local function add_generator(d)
  local x, y, px, py, needs = gen_place(d, d.gens)
  if needs then district_pole(d, px, py) end
  local b = put(d.w, "boiler", x, y, defines.direction.north)
  local e1 = put(d.w, "steam-engine", x, y - 3.5, defines.direction.north)
  local e2 = put(d.w, "steam-engine", x, y - 8.5, defines.direction.north)
  d.gens = d.gens + 1
  d.engine = d.engine or e1
  d.w.boilers = d.w.boilers or {}
  table.insert(d.w.boilers, b)
end
local function gen_y(d) return d.a[2] + d.genrows * 14 + 1 end
local function slot(d, n) -- centre of machine slot n, its pole, whether it needs a pole
  local x0, y0 = d.a[1], gen_y(d)
  if d.tier == 1 or not MOD then return x0 + (n % 20) * 6 + 2.5, y0 + math.floor(n / 20) * 6 + 2.5, x0 + (n % 20) * 6 + 5.5, y0 + math.floor(n / 20) * 6 + 2.5, true end
  if d.tier == 2 then return x0 + (n % 15) * 8 + 3.5, y0 + math.floor(n / 15) * 8 + 3.5, x0 + (n % 15) * 8 + 7.5, y0 + math.floor(n / 15) * 8 + 3.5, true end
  local block, k = math.floor(n / 8), n % 8
  if k >= 4 then k = k + 1 end
  local bx, by = x0 + (block % 7) * 18 + 9, y0 + math.floor(block / 7) * 18 + 9
  return bx + (k % 3 - 1) * 6 + 0.5, by + (math.floor(k / 3) - 1) * 6 + 0.5, bx, by, n % 8 == 0
end
local function plant_room(d) return math.min(d.genrows * (d.tier == 3 and 28 or 30) * 1.8e6, d.cap * 0.95) end
local function district_for(w, tier, watts)
  -- The highest voltage with room wins, as a player moves on to better poles.
  local best
  for _, d in pairs(w.districts) do
    if d.tier >= tier and d.used < d.slots - 1 and d.load + watts <= plant_room(d) * 0.93 and (not best or d.tier < best.tier) then best = d end
  end
  if best then return best end
  local top = top_tier()
  if top < tier then return nil end
  -- A new network takes the best voltage that the player can pay for.
  return new_district(w, math.max(tier, math.min(top, 2)))
end

------------------------------------------------------------------ builder: one job at a time
local job                -- {what, items, secs, fn, w, x, y}
local at = {x = 0, y = 0}
local waits, spent = {}, {}   -- seconds the player stood waiting, by item; seconds of building, by kind
local first_seen = {}
local crafted = {}
local function pole_cost(list, d_tier, n) local p = POLE[d_tier] list[p] = (list[p] or 0) + (n or 1) end
local function kit(list, n)
  if F.recipes["assembling-machine-1"].enabled then list.inserter = (list.inserter or 0) + 2 * n list["transport-belt"] = (list["transport-belt"] or 0) + 4 * n end
end
local BUILD = 1.2 -- seconds of work for each thing placed, with its belts
local furnaces_first
local function set_job(j)
  j.started = now
  j.have = {}
  job = j
end

local function serve_later(w, m) m.slot = #w.machines + 1 w.machines[#w.machines + 1] = m end
local function add_machine(w, rec, m, d)
  local x, y, px, py, needs, e
  if m.burner then
    if not w.yard then w.yard = {a = find_area(w, 126, 60), n = 0} table.insert(w.areas, w.yard.a) clear_area(w, w.yard.a) end
    local n = w.yard.n w.yard.n = n + 1
    if n >= 41 * 19 then error("the furnace yard is full") end
    e = put(w, m.name, w.yard.a[1] + (n % 41) * 3 + 1.5, w.yard.a[2] + math.floor(n / 41) * 3 + 1.5)
  else
    local wide = E[m.name].tile_width
    if wide > 5 then
      local a = find_area(w, wide + 6, wide + 6)
      table.insert(w.areas, a) clear_area(w, a)
      local p = district_pole(d, a[1] + 1, a[2] + 4)
      -- One pole on each side of a silo's corner is enough to supply it.
      e = put(w, m.name, a[1] + 2 + wide / 2 + (d.tier == 1 and 0 or 0), a[2] + 2 + wide / 2)
    else
      x, y, px, py, needs = slot(d, d.used)
      d.used = d.used + 1
      if needs then district_pole(d, px, py) end
      e = put(w, m.name, x, y)
    end
    d.load = d.load + m.w
  end
  if e.type == "assembling-machine" or e.type == "rocket-silo" then if not m.fixed then e.set_recipe(rec.name) end end
  local rate = m.speed / rec.time
  local mach = {e = e, rec = rec, m = m, d = d, runs = rate, batch = 2 + math.ceil(rate * 1.2)}
  w.lines[rec.name] = w.lines[rec.name] or {}
  table.insert(w.lines[rec.name], mach)
  serve_later(w, mach)
  return mach
end
function line_rate(w, name) local sum = 0 for _, m in pairs(w.lines[name] or {}) do sum = sum + m.runs end return sum end

------------------------------------------------------------------ mining
local function find_patches(w)
  -- Cells of 32 tiles that touch and hold the same ore are one patch.
  local cells, patches = {}, {}
  for _, e in pairs(w.s.find_entities_filtered{type = "resource"}) do
    local cx, cy = math.floor(e.position.x / 32), math.floor(e.position.y / 32)
    local key = e.name .. ":" .. cx .. ":" .. cy
    local c = cells[key]
    if not c then c = {name = e.name, cx = cx, cy = cy, n = 0, x = 0, y = 0, sum = 0} cells[key] = c end
    c.n = c.n + 1 c.x = c.x + e.position.x c.y = c.y + e.position.y c.sum = c.sum + e.amount
  end
  for key, first in pairs(cells) do
    if not first.done then
      local p, queue = {name = first.name, n = 0, x = 0, y = 0, sum = 0}, {first}
      first.done = true
      while #queue > 0 do
        local c = table.remove(queue)
        p.n = p.n + c.n p.x = p.x + c.x p.y = p.y + c.y p.sum = p.sum + c.sum
        for dx = -1, 1 do for dy = -1, 1 do
          local o = cells[c.name .. ":" .. (c.cx + dx) .. ":" .. (c.cy + dy)]
          if o and not o.done then o.done = true queue[#queue + 1] = o end
        end end
      end
      patches[key] = p
    end
  end
  w.patches = {}
  for _, p in pairs(patches) do
    p.x, p.y = p.x / p.n, p.y / p.n
    p.d = math.sqrt((p.x - w.home.x) ^ 2 + (p.y - w.home.y) ^ 2)
    local fluid = E[p.name].resource_category ~= "basic-solid"
    if p.n >= (fluid and 1 or 30) then w.patches[p.name] = w.patches[p.name] or {} table.insert(w.patches[p.name], p) end
  end
  for _, list in pairs(w.patches) do table.sort(list, function(a, b) return a.d < b.d end) end
end
local RAW = {coal = 0.7, stone = 0.7, ["crude-oil"] = 0.02}
local function read_raw(w)
  w.source = {}
  w.raw.water = 0.0005
  for name in pairs(w.patches) do
    local p = E[name].mineable_properties
    if not p.required_fluid then
      for _, q in pairs(p.products) do
        -- Far ore costs more: longer lines of poles and belts.
        w.raw[q.name] = math.min(w.raw[q.name] or 99, (RAW[q.name] or (q.type == "fluid" and 0.02 or 1)) * (1 + w.patches[name][1].d / 300))
        w.source[q.name] = {ore = name, fluid = q.type == "fluid", yield = (q.amount or (q.amount_min + q.amount_max) / 2) * (q.independent_probability or 1), time = p.mining_time, cat = E[name].resource_category}
      end
    end
  end
  if w.patches["crude-oil"] and not F.technologies["oil-processing"].researched then w.oil_waits = true end
end
local function drill_for(w, src)
  local top = top_tier()
  if src.fluid then return can_build("pumpjack") and top >= 1 and "pumpjack" or nil end
  if top >= 1 and can_build("electric-mining-drill") then return "electric-mining-drill" end
  if can_build("burner-mining-drill") then return "burner-mining-drill" end
end
-- Positions for drills on a patch, nearest first.
local function drill_spots(w, patch, drill)
  local s, spots = w.s, {}
  if E[drill].resource_categories["basic-fluid"] then
    for _, e in pairs(s.find_entities_filtered{name = patch.name, position = {patch.x, patch.y}, radius = 90}) do spots[#spots + 1] = {x = e.position.x, y = e.position.y, dir = defines.direction.north} end
  elseif drill == "burner-mining-drill" then
    for gx = -8, 8 do for gy = -4, 4 do spots[#spots + 1] = {x = math.floor(patch.x) + gx * 2 + 1, y = math.floor(patch.y) + gy * 4 + 1, dir = defines.direction.south, small = true} end end
  else
    local r = 60
    for row = -8, 8 do for col = -18, 18 do
      local x, y = math.floor(patch.x) + col * 3 + 0.5, math.floor(patch.y) + row * 7 + 0.5
      spots[#spots + 1] = {x = x, y = y, dir = defines.direction.south, gap = y + 2, pole = col % 2 == 0}
      spots[#spots + 1] = {x = x, y = y + 4, dir = defines.direction.north, gap = y + 2, pole = col % 2 == 0}
    end end
  end
  local good = {}
  for _, p in pairs(spots) do
    local area = p.small and {{p.x - 1, p.y - 1}, {p.x + 1, p.y + 1}} or {{p.x - 1.5, p.y - 1.5}, {p.x + 1.5, p.y + 1.5}}
    if E[drill].resource_categories["basic-fluid"] or s.count_entities_filtered{name = patch.name, area = area} >= (p.small and 3 or 5) then
      p.q = (p.x - patch.x) ^ 2 + (p.y - patch.y) ^ 2
      good[#good + 1] = p
    end
  end
  table.sort(good, function(a, b) return a.q < b.q end)
  return good
end
local function mine_rate(w, item)
  local sum = 0
  for _, m in pairs(w.miners) do if m.item == item and not m.dead and not (m.left and m.left < m.rate * 2400) then sum = sum + m.rate end end -- drills on their last 40 minutes don't count, so a new field opens in time
  return sum
end
local function pick_patch(w, item, drill)
  local src = w.source[item]
  for _, p in pairs(w.patches[src.ore] or {}) do
    if not p.empty then
      p.spots = p.spots or {}
      if not p.spots[drill] then p.spots[drill] = {list = drill_spots(w, p, drill), at = 0} end
      local q = p.spots[drill]
      while q.at < #q.list do
        local c = q.list[q.at + 1]
        if w.s.can_place_entity{name = drill, position = {c.x, c.y}, direction = c.dir, force = F, build_check_type = defines.build_check_type.manual} then return p, q end
        q.at = q.at + 1
      end
      if drill ~= "burner-mining-drill" then
        p.empty = true
        say("patch", "patch of " .. p.name .. " at " .. math.floor(p.d) .. " tiles is full of drills")
      end
    end
  end
end
local function place_drill(w, item, drill, p, q, d)
  local c = q.list[q.at + 1]
  q.at = q.at + 1
  if not w.s.can_place_entity{name = drill, position = {c.x, c.y}, direction = c.dir, force = F, build_check_type = defines.build_check_type.manual} then return end
  local src = w.source[item]
  local e = put(w, drill, c.x, c.y, c.dir)
  local m = {e = e, item = item, d = d, burner = drill == "burner-mining-drill"}
  local proto = E[drill]
  if src.fluid then
    local r = w.s.find_entities_filtered{name = src.ore, position = {c.x, c.y}, radius = 2}[1]
    m.rate = 10 * (r and r.amount / E[src.ore].normal_resource_amount or 1) * proto.mining_speed * src.yield / 10
    m.fluid = true
    if d then
      local n = d.w.s.find_non_colliding_position(POLE[d.tier], {c.x + 2.5, c.y}, 5, 0.5)
      local pl = pole(d, POLE[d.tier], n.x, n.y)
      if not d.root then d.root = pl else join(d, pl) end
    end
  else
    m.rate = proto.mining_speed / src.time * src.yield
    local t = e.drop_position
    local chest = w.s.find_entities_filtered{name = "wooden-chest", position = t, radius = 0.4}[1]
    if not chest then
      if not w.s.can_place_entity{name = "wooden-chest", position = t, force = F} then e.destroy() return end
      chest = put(w, "wooden-chest", t.x, t.y)
    end
    m.chest = chest
    if d then
      local key = math.floor(c.x / 6) .. ":" .. c.gap
      p.done = p.done or {}
      -- A pole serves the drills next to it. Place one if this drill has no supply yet.
      if not e.is_connected_to_electric_network() then
        local spot
        for _, dx in pairs({1.5, -1.5, 2.5, -2.5}) do
          if w.s.can_place_entity{name = POLE[d.tier] == "substation" and "small-electric-pole" or POLE[d.tier], position = {c.x + dx - 0.5, c.gap}, force = F} then spot = {x = c.x + dx - 0.5, y = c.gap} break end
        end
        if spot then
          local pl = pole(d, POLE[d.tier], spot.x, spot.y)
          if not d.root then d.root = pl else
            local n, long = join(d, pl)
            if n > 0 then w.pole_debt = (w.pole_debt or 0) + n w.long = long end
          end
        end
      end
    end
  end
  if d then d.load = d.load + proto.get_max_energy_usage() * 60 end
  m.p = p
  w.miners[#w.miners + 1] = m
  serve_later(w, m)
  return m
end

------------------------------------------------------------------ what is needed, and how fast
local PACKS = {["automation-science-pack"] = true}
local target          -- technology being researched
local function spm()
  local n = 0
  if not target then return 20 end
  local level = 1
  for _, i in pairs(target.research_unit_ingredients) do n = n + 1 end
  if n <= 1 then return CFG.spm * 0.4 elseif n == 2 then return CFG.spm * 0.7 end
  return CFG.spm
end
local GOODS = {["iron-plate"] = 1, ["iron-gear-wheel"] = 0.25, ["electronic-circuit"] = 0.25, ["copper-plate"] = 0.3, ["steel-plate"] = 0.15, ["stone-brick"] = 0.1, stone = 0.1}
local function plan(w)
  local need, runs, depth = {}, {}, {}
  local function want(item, rate, stack, level)
    if rate <= 0 or level > 40 then return end
    rate = rate * (w.boost[item] or 1)
    need[item] = (need[item] or 0) + rate
    depth[item] = math.max(depth[item] or 0, level)
    if w.raw[item] or item == "water" or stack[item] then return end
    local rec = info[w.best[item] or ""]
    if not rec then w.missing[item] = true return end
    local n = rate / (rec.outs[item] - (rec.ins[item] or 0))
    runs[rec.name] = (runs[rec.name] or 0) + n
    stack[item] = true
    for i, a in pairs(rec.ins) do if i ~= item then want(i, n * a, stack, level + 1) end end
    stack[item] = nil
  end
  w.missing = {}
  if w == N then
    local rate = spm() / 60
    for _, i in pairs(target and target.research_unit_ingredients or {}) do want(i.name, rate * i.amount, {}, 1) end
    local scale = spm() / CFG.spm
    for item, r in pairs(GOODS) do if w.best[item] or w.raw[item] then want(item, r * scale, {}, 1) end end
  end
  for item, n in pairs(w.extra) do want(item, n / 200, {}, 1) end
  for item, n in pairs(w.goal or {}) do want(item, math.max(n / 300, 0.1), {}, 1) end
  -- Fuel for boilers and furnaces
  local heat = 0
  for _, d in pairs(w.districts) do heat = heat + math.min(d.load, d.gens * 1.8e6) end
  for _, m in pairs(w.machines) do if (m.burner or m.m and m.m.burner) and m.e.valid then heat = heat + 90000 end end
  if w.raw.coal then want("coal", heat / 4e6 * 1.1, {}, 1) end
  w.need, w.runs, w.depth = need, runs, depth
end

------------------------------------------------------------------ choosing the next job
local function round_up(n) return math.ceil(n - 1e-6) end
local function job_generator(w, d, n)
  local items = {boiler = n, ["steam-engine"] = 2 * n, pipe = 4 * n}
  pole_cost(items, d.tier, d.tier == 3 and math.ceil(n / 4) or n)
  if not d.pump then items["offshore-pump"] = 1 end
  set_job{what = "generators", items = items, secs = n * 4 * BUILD, w = w, x = d.a[1], y = d.a[2], fn = function() for _ = 1, n do add_generator(d) end d.pump = true end}
end
local function job_line(w, rec, m, n)
  local d
  if not m.burner then
    d = district_for(w, tier_of(m.name), m.w * n)
    if not d and n > 1 then n = 1 d = district_for(w, tier_of(m.name), m.w) end
    if not d then return end
    if d.gens * 1.8e6 < math.min(d.load + m.w * n, plant_room(d)) then return job_generator(w, d, math.max(1, math.min(10, round_up((d.load + m.w * n * 1.3) / 1.8e6) - d.gens))) end
  end
  local items = {[m.name] = n}
  kit(items, n)
  if d then pole_cost(items, d.tier, d.tier == 3 and math.ceil(n / 8) or n) end
  if rec.fluid then items.pipe = (items.pipe or 0) + 6 * n end
  if not w.lines[rec.name] then say("line", "first " .. m.name .. " for " .. rec.name) end
  local first = not w.lines[rec.name]
  set_job{what = "line " .. rec.name, items = items, w = w, x = d and d.a[1] or 0, y = d and d.a[2] or 0,
    secs = n * 3 * BUILD + (first and CFG.think or 0), fn = function() for _ = 1, n do add_machine(w, rec, m, d) end end}
  return true
end
local function job_mine(w, item, missing)
  local src = w.source[item]
  local drill = drill_for(w, src)
  if not drill then return end
  local p, q = pick_patch(w, item, drill)
  if not p then
    if not w.dry[item] then w.dry[item] = true say("STUCK", "no patch left for " .. item .. " within the known map") w.raw[item] = w.raw[item] * 6 price(w) end
    return
  end
  local burner = drill == "burner-mining-drill"
  if burner and mine_rate(w, item) >= 5 then return end
  local each = src.fluid and 5 or E[drill].mining_speed / src.time * src.yield
  local n = math.max(1, math.min(burner and 1 or 8, round_up(missing / each)))
  local d, watts = nil, E[drill].get_max_energy_usage() * 60
  if not burner then
    -- Drills run on any voltage. The nearest network with room gets them, but not one of substations.
    local best
    for _, c in pairs(w.districts) do
      if c.tier < 3 and c.load + watts * n <= plant_room(c) * 0.93 then
        local dist = (c.a[1] + 60 - p.x) ^ 2 + (c.a[2] + 40 - p.y) ^ 2
        if not best or dist < best then best, d = dist, c end
      end
    end
    if not d then d = new_district(w, math.min(2, top_tier())) end
    if d.gens * 1.8e6 < d.load + watts * n then return job_generator(w, d, math.max(1, math.min(10, round_up((d.load + watts * n * 1.3) / 1.8e6) - d.gens))) end
  end
  local items = {[drill] = n}
  if not src.fluid then items["wooden-chest"] = n end
  local dist = math.sqrt(p.x ^ 2 + p.y ^ 2)
  if d then
    pole_cost(items, d.tier, n)
    if not p.used then
      local long = LONG[d.tier] if not can_build(long) then long = POLE[d.tier] end
      if not MOD and can_build("big-electric-pole") then long = "big-electric-pole" end
      local gap = math.max(0, math.sqrt((d.a[1] + 60 - p.x) ^ 2 + (d.a[2] + 40 - p.y) ^ 2) - 60)
      items[long] = (items[long] or 0) + math.ceil(gap / (E[long].get_max_wire_distance() - 1.5))
      items["transport-belt"] = math.floor(p.d)
    end
  end
  local first = not p.used
  set_job{what = "mine " .. item, items = items, w = w, x = p.x, y = p.y, secs = n * 3 * BUILD + (first and p.d / 8 or 0), fn = function()
    if first then p.used = true say("mine", item .. " at " .. math.floor(p.d) .. " tiles, " .. string.format("%.0fk", p.sum / 1000) .. " in the patch") end
    for _ = 1, n do
      local a, b = pick_patch(w, item, drill)
      if a then place_drill(w, item, drill, a, b, d) end
    end
  end}
  return true
end
local function lab_need() return round_up(spm() / 60 * (target and target.research_unit_energy / 60 or 30) / (1 + F.laboratory_speed_modifier)) end
local LAB = {name = "lab"}
local function job_lab(w, n)
  local watts = E.lab.get_max_energy_usage() * 60
  local d = district_for(w, 1, watts * n)
  if not d then return end
  if d.gens * 1.8e6 < d.load + watts * n then return job_generator(w, d, math.max(1, round_up((d.load + watts * n * 1.3) / 1.8e6) - d.gens)) end
  local items = {lab = n} kit(items, n) pole_cost(items, d.tier, n)
  set_job{what = "labs", items = items, w = w, x = d.a[1], y = d.a[2], secs = n * 3 * BUILD, fn = function()
    for _ = 1, n do
      local x, y, px, py, needs = slot(d, d.used) d.used = d.used + 1
      if needs then district_pole(d, px, py) end
      local e = put(w, "lab", x, y) d.load = d.load + watts
      local m = {e = e, lab = true, d = d} w.labs[#w.labs + 1] = m serve_later(w, m)
    end
  end}
  return true
end

-- Follow a shortage down to the machine or drill that holds everything up, as a player does by looking along the belts.
local function busy(w, name)
  local n, sum = 0, 0
  for _, m in pairs(w.lines[name] or {}) do n = n + 1 sum = sum + (m.ema or 1) end
  return n > 0 and sum / n or 1
end
local function short_of(w, item, amount) return (w.pool[item] or 0) < amount end
local function chase(w, item, seen, only_furnaces)
  if seen[item] or item == "water" then return end
  seen[item] = true
  if w.raw[item] then
    if only_furnaces or not w.source[item] then return end
    local have, need = mine_rate(w, item), w.need[item] or 0
    if have < math.max(need * 1.3, 0.5) and drill_for(w, w.source[item]) then return job_mine(w, item, math.max(need * 1.3 - have, have * 0.3)) end
    return
  end
  local rec = info[w.best[item] or ""]
  if not rec then return end
  local m = machine_for(rec, w)
  if not m or m.name == "hand" then return end
  local list = w.lines[rec.name]
  local starved
  if list then
    for i, a in pairs(rec.ins) do
      if i ~= "water" and short_of(w, i, math.max(a * 2, 5)) then starved = i if chase(w, i, seen, only_furnaces) then return true end end
    end
    if starved and busy(w, rec.name) < 0.85 then return end
    if busy(w, rec.name) < 0.85 then return end
  end
  if only_furnaces and not m.burner then return end
  local each, have = m.speed / rec.time, line_rate(w, rec.name)
  local need = (w.runs[rec.name] or 0) * 1.4
  if have >= need and list then return end
  return job_line(w, rec, m, math.max(1, math.min(10, round_up((need - have) / each), list and #list or 1)))
end
function furnaces_first(w)
  for _, item in ipairs({"iron-plate", "copper-plate", "stone-brick"}) do
    if short_of(w, item, 5) and chase(w, item, {}, true) then return true end
  end
end
local function decide(w)
  if job then return end
  for _, item in ipairs({"coal", "iron-plate", "copper-plate", "stone"}) do
    if (w.need[item] or 0) > 0 and short_of(w, item, 0.15 * cap(w, item)) and chase(w, item, {}) then return end
  end
  if w == N and target and top_tier() >= 1 and #w.labs > 0 then
    local list = {}
    for _, i in pairs(target.research_unit_ingredients) do list[#list + 1] = i.name end
    table.sort(list, function(a, b) if (w.pool[a] or 0) ~= (w.pool[b] or 0) then return (w.pool[a] or 0) < (w.pool[b] or 0) end return a < b end)
    if short_of(w, list[1], 10) and w.toggle then w.toggle = false if chase(w, list[1], {}) then return end end
    w.toggle = true
  end
  local options = {}
  local function option(ratio, depth, fn, text) options[#options + 1] = {ratio = ratio, depth = depth, fn = fn, text = text} end
  for item, rate in pairs(w.need) do
    if w.raw[item] and w.source[item] and not (w.source[item].fluid and not F.technologies["oil-processing"].researched and MOD == nil) then
      local have = mine_rate(w, item)
      if have < rate then option(have / rate * (item == "coal" and 0.6 or 1), w.depth[item] + 5, function() return job_mine(w, item, rate - have) end, "mine " .. item) end
    end
  end
  for name, rate in pairs(w.runs) do
    local rec = info[name]
    local m = machine_for(rec, w)
    if m then
      local have, main = line_rate(w, name), nil
      local each = m.speed / rec.time
      if have < rate * 0.97 then
        local n = math.max(1, math.min(10, round_up((rate - have) / each)))
        if have == 0 then n = math.min(n, 2) end
        n = math.min(n, math.max(1, #(w.lines[name] or {}) * 2))
        local depth = 0
        for o in pairs(rec.outs) do depth = math.max(depth, w.depth[o] or 0) end
        option(have / rate, depth, function() return job_line(w, rec, m, n) end, name)
      end
    end
  end
  for name, sink in pairs(w.sinks) do
    if sink.want > #(w.lines[name] or {}) then option(0.5, 50, function() return job_line(w, info[name], sink.m, 1) end, "sink " .. name) end
  end
  if w == N and top_tier() >= 1 then
    local want = lab_need()
    if #w.labs < want then option(#w.labs / want, 0.5, function() return job_lab(w, math.min(want - #w.labs, math.max(1, #w.labs))) end, "labs") end
  end
  table.sort(options, function(a, b)
    if math.abs(a.ratio - b.ratio) > 0.12 then return a.ratio < b.ratio end
    if a.depth ~= b.depth then return a.depth > b.depth end
    return a.text < b.text
  end)
  -- The comparison above is not strict, so only the first few choices matter.
  for _, o in ipairs(options) do o.fn() if job then return end end
  w.idle = (w.idle or 0) + 1
end

------------------------------------------------------------------ hand crafting and hand mining
local craft            -- {rec, times, done}
local function find_craft(w, item, count, seen)
  if seen[item] then return end
  seen[item] = true
  for _, name in pairs(by_product[item] or {}) do
    local rec, r = info[name], F.recipes[name]
    if r and r.enabled and not r.hidden and by_hand(rec) and not name:find("^ds%-improvised") then
      local times, lack = math.min(20, math.ceil(count / rec.outs[item])), nil
      for i, a in pairs(rec.ins) do
        local have = math.floor((w.pool[i] or 0) / a)
        if have < 1 then lack = lack or {} lack[i] = a * times end
        times = math.min(times, math.max(have, 1))
      end
      if not lack then return rec, times end
      for i, a in pairs(lack) do
        if not w.raw[i] then
          local sub, n = find_craft(w, i, a, seen)
          if sub then return sub, n end
        end
      end
    end
  end
end
local depth_guard = 0
local function step_hand(w, seconds)
  if craft and now >= craft.done then
    for o, a in pairs(craft.rec.outs) do add(w, o, a * craft.times) crafted[o] = (crafted[o] or 0) + a * craft.times end
    craft = nil
  end
  if craft then return end
  local goals = {}
  if job then for item, n in pairs(job.items) do local miss = n - (job.have[item] or 0) - (w.pool[item] or 0) if miss > 0 then goals[#goals + 1] = {item, miss} end end end
  if #goals == 0 and target and w == N then
    for _, i in pairs(target.research_unit_ingredients) do
      if not (w.lines[w.best[i.name] or ""] and #w.lines[w.best[i.name]] >= 3) and (w.pool[i.name] or 0) < 10 * i.amount then goals[#goals + 1] = {i.name, 2} end
    end
  end
  table.sort(goals, function(a, b) return a[1] < b[1] end)
  for _, g in ipairs(goals) do
    local rec, times = find_craft(w, g[1], g[2], {})
    if rec then
      for i, a in pairs(rec.ins) do take(w, i, a * times) end
      craft = {rec = rec, times = times, done = now + rec.time * times * 60}
      return
    end
  end
end

-- What the job still lacks and nothing in stock can make: tell the plan, and mine by hand.
local function shortfall(w)
  local out, gross = {}, {}
  local function look(item, n, level)
    if n > 0 then gross[item] = (gross[item] or 0) + n end
    n = n - (w.pool[item] or 0)
    if n <= 0 or level > 12 then return end
    if w.raw[item] or item == "wood" then out[item] = (out[item] or 0) + n return end
    local rec
    for _, name in pairs(by_product[item] or {}) do
      if F.recipes[name] and F.recipes[name].enabled and by_hand(info[name]) and not name:find("improvised") then rec = info[name] break end
    end
    if rec then for i, a in pairs(rec.ins) do look(i, a * math.ceil(n / rec.outs[item]), level + 1) end
    else out[item] = (out[item] or 0) + n end
  end
  for item, n in pairs(job.items) do look(item, n - (job.have[item] or 0), 1) end
  return out, gross
end
local function dig(w, item, seconds)
  add(w, item, item == "wood" and 4 * seconds or 0.5 * seconds / (w.source[item] and w.source[item].time or 1))
  spent.digging = (spent.digging or 0) + seconds
end
local function step_job(w, seconds)
  -- Fires need coal first. Every other moment goes to it while there is almost none, so that the job goes on too.
  if (w.pool.coal or 0) < 10 and w.raw.coal and (not job or not job.ready) and #w.miners < 60 and now % 60 > 30 then dig(w, "coal", seconds) if not job then return end end
  if not job then
    for _, item in ipairs({"ds-magnetite", "iron-ore", "ds-chalcopyrite", "copper-ore", "stone"}) do
      if w.raw[item] and (w.need[item] or 0) > 0 and (w.pool[item] or 0) < 20 then dig(w, item, seconds) return end
    end
    return
  end
  if not job.ready then
    local missing
    for item, n in pairs(job.items) do
      local miss = n - (job.have[item] or 0)
      if miss > 0 then
        local got = math.min(miss, math.floor(w.pool[item] or 0))
        if got > 0 then take(w, item, got) job.have[item] = (job.have[item] or 0) + got end
        if got < miss then missing = item end
      end
    end
    if missing then
      waits[missing] = (waits[missing] or 0) + seconds
      job.waited = (job.waited or 0) + seconds
      local short, gross = shortfall(w)
      w.extra, w.held, w.held_for = {}, {}, {}
      for item, n in pairs(gross) do w.held[item] = n end
      for item in pairs(short) do
        if w.best[item] then w.held_for[w.best[item]] = true end
      end
      for item, n in pairs(short) do if item ~= "wood" then w.extra[item] = n end end
      -- Nothing makes this yet: put up one machine for it first, then come back to this job.
      for item in pairs(short) do
        local rec = info[w.best[item] or ""]
        if rec and not w.raw[item] and job.what ~= "line " .. rec.name and not w.lines[rec.name] and (depth_guard or 0) < 6 then
          local m = machine_for(rec, w)
          if m then
            local old = job
            job = nil
            job_line(w, rec, m, 1)
            if job then
              for i, n in pairs(old.have) do add(w, i, n) w.made[i] = w.made[i] - n end
              depth_guard = (depth_guard or 0) + 1
              return
            end
            job = old
          end
        end
      end
      -- While waiting for plates with ore to spare, a few more furnaces come first.
      if job.waited % 60 == 0 and not (now < (w.switched or 0)) then
        local old = job
        job = nil
        if furnaces_first(w) and job.what ~= old.what then
          for i, n in pairs(old.have) do add(w, i, n) w.made[i] = w.made[i] - n end
          w.switched = now + 300 * 60
          return
        end
        job = old
      end
      if job.waited > 3600 then
        say("STUCK", job.what .. " waited an hour for " .. missing)
        for i, n in pairs(job.have) do add(w, i, n) w.made[i] = w.made[i] - n end
        job = nil
        CFG.stuck = (CFG.stuck or 0) + 1
        if CFG.stuck >= 3 then CFG.finish = now end
        return
      end
      local best
      for item in pairs(short) do
        if item == "wood" or w.raw[item] and w.source[item] and not w.source[item].fluid then if not best or item < best then best = item end end
      end
      -- Everything still smelts from ore, so also dig what the furnaces lack.
      if not best then
        for item in pairs(short) do
          local rec = info[w.best[item] or ""]
          if rec then for i in pairs(rec.ins) do if w.raw[i] and w.source[i] and not w.source[i].fluid and (w.pool[i] or 0) < 20 then best = i end end end
        end
        -- After a blackout the crushers stand still, but furnaces still take raw ore.
        for plate, ore in pairs({["iron-plate"] = "ds-magnetite", ["copper-plate"] = "ds-chalcopyrite"}) do
          if not best and MOD and short[plate] and (w.pool[ore] or 0) < 40 and w.lines[ore == "ds-magnetite" and "ds-smelt-raw-magnetite" or "ds-smelt-raw-chalcopyrite"] then best = ore end
        end
        if not best and (w.pool.coal or 0) < 10 and w.raw.coal then best = "coal" end
      end
      if best and (w.pool[best] or 0) < 400 then
        dig(w, best, seconds)
      end
      if job.waited % 1800 == 0 then
        local t = {} for i, n in pairs(short) do t[#t + 1] = i .. "=" .. math.floor(n) end
        say("waiting", job.what .. " for " .. job.waited / 60 .. " min, lacks " .. missing .. " | " .. table.concat(t, " "))
      end
      return
    end
    w.extra, w.held, w.held_for = {}, {}, {}
    local walk = math.sqrt((job.x - at.x) ^ 2 + (job.y - at.y) ^ 2) / 8.9
    at = {x = job.x, y = job.y}
    job.ready = now + (walk + job.secs) * 60
    local kind = job.what:match("^%S+")
    spent[kind] = (spent[kind] or 0) + walk + job.secs
  end
  if now >= job.ready then
    local j = job
    job = nil
    depth_guard = 0
    j.fn()
  end
end

------------------------------------------------------------------ serving machines from the stock
local ST = defines.entity_status
local function drain(w, e, name)
  for index = 1, e.fluids_count do
    local f = e.get_fluid(index)
    if f and f.name == name and f.amount > 0.01 then
      local got = e.remove_fluid(index, f.amount)
      if got then add(w, name, got.amount) end
    end
  end
end
local function serve(w, m)
  local e = m.e
  if not e.valid then m.dead = true return end
  if (m.burner or m.m and m.m.burner) and ((w.pool.coal or 0) >= 20 or (m.item == "coal") or #w.districts == 0) then
    local fuel = e.get_fuel_inventory()
    local n = fuel.get_item_count("coal")
    if n < 3 and (w.pool.coal or 0) >= 3 then local got = fuel.insert{name = "coal", count = 5 - n} take(w, "coal", got) end
  end
  if m.lab then
    if target then for _, i in pairs(target.research_unit_ingredients) do
      local inv = e.get_inventory(defines.inventory.lab_input)
      if inv.get_item_count(i.name) < 2 * i.amount and (w.pool[i.name] or 0) >= i.amount then take(w, i.name, inv.insert{name = i.name, count = i.amount * 2 <= w.pool[i.name] and i.amount * 2 or i.amount}) end
    end end
    return
  end
  if m.item then
    if m.fluid then
      if (w.pool[m.item] or 0) < cap(w, m.item) then drain(w, e, m.item) end
    elseif m.chest.valid then
      if (w.pool[m.item] or 0) < cap(w, m.item) then
        local inv = m.chest.get_inventory(defines.inventory.chest)
        for _, c in pairs(inv.get_contents()) do inv.remove{name = c.name, count = c.count} add(w, c.name, c.count) end
      end
    end
    if not m.fluid and now >= (m.check or 0) then
      m.check = now + 7200
      local p, sum = e.position, 0
      for _, r in pairs(w.s.find_entities_filtered{type = "resource", area = {{p.x - 1.5, p.y - 1.5}, {p.x + 1.5, p.y + 1.5}}}) do sum = sum + r.amount end
      m.left = sum
    end
    if e.status == ST.no_minable_resources and not m.dead then m.dead = true w.depleted = (w.depleted or 0) + 1 e.destroy() end
    return
  end
  local rec = m.rec
  local out = e.get_output_inventory()
  local full
  if out and not out.is_empty() then
    for _, c in pairs(out.get_contents()) do
      -- A byproduct with nowhere to go blocks the machine, so the player puts it in chests.
      local spare = rec.main ~= c.name and w.best[c.name] ~= rec.name
      if (w.pool[c.name] or 0) < cap(w, c.name) or spare then
        if spare and (w.pool[c.name] or 0) >= cap(w, c.name) then
          if not w.surplus[c.name] then say("surplus", c.name .. " piles up from " .. rec.name) end
          w.surplus[c.name] = (w.surplus[c.name] or 0) + c.count
        end
        local got = out.remove{name = c.name, count = c.count} add(w, c.name, got)
      else full = c.name end
    end
  end
  for o in pairs(rec.outs) do
    if is_fluid(o) and not rec.ins[o] then
      if (w.pool[o] or 0) < cap(w, o) then drain(w, e, o)
      else full = o w.full[o] = (w.full[o] or 0) + 1 end
    end
  end
  local go = true
  if m.m.gate then go = (w.pool[m.m.gate] or 0) > 0.6 * cap(w, m.m.gate) end
  if go then
    for i, a in pairs(rec.ins) do
      if is_fluid(i) then
        local have = e.get_fluid_count(i)
        local want = a * m.batch - have
        if want > 0 then
          if i == "water" then e.insert_fluid{name = i, amount = want}
          else want = math.min(want, w.pool[i] or 0) if want > 0.01 then local got = e.insert_fluid{name = i, amount = want} take(w, i, got) end end
        end
      else
        local inv = e.get_inventory(defines.inventory.crafter_input)
        local want = a * m.batch - inv.get_item_count(i)
        -- What the builder is waiting for is not fed to machines, unless they make something else that the builder waits for.
        local held = w.held[i]
        if held and not w.held_for[rec.name] then want = math.min(want, math.floor((w.pool[i] or 0) - held)) end
        want = math.min(want, math.floor(w.pool[i] or 0))
        if want > 0 then take(w, i, inv.insert{name = i, count = want}) end
      end
    end
  end
  local s = e.status
  m.seen, m.work = (m.seen or 0) + 1, (m.work or 0) + ((s == ST.working or e.is_crafting()) and 1 or 0)
  m.ema = (m.ema or 0.5) * 0.98 + ((s == ST.working or e.is_crafting()) and 0.02 or 0)
  m.seen2, m.work2 = (m.seen2 or 0) + 1, (m.work2 or 0) + ((s == ST.working or e.is_crafting()) and 1 or 0)
  if s == ST.low_power or s == ST.no_power then w.low = (w.low or 0) + 1 end
  if e.disabled_by_script then w.stopped = (w.stopped or 0) + 1 end
end

-- Fluids with nowhere to go: crack them, vent them, or put up another tank.
local function relieve(w)
  for fluid, n in pairs(w.full) do
    if n > 20 then
      local pick
      for name, rec in pairs(info) do
        if rec.ins[fluid] and F.recipes[name] and F.recipes[name].enabled and not F.recipes[name].hidden and fits(rec.cond, w) then
          local ok, useful = true, name:find("^ds%-vent") ~= nil
          for i in pairs(rec.ins) do if i ~= fluid and i ~= "water" then ok = false end end
          for o in pairs(rec.outs) do if is_fluid(o) and (w.pool[o] or 0) < 0.9 * cap(w, o) and (w.need[o] or 0) > 0 then useful = true end end
          local m = ok and useful and machine_for(rec, w)
          if m and (not pick or pick.vent) then pick = {name = name, m = m, vent = name:find("^ds%-vent") ~= nil} end
        end
      end
      if pick then
        local sink = w.sinks[pick.name]
        if not sink then
          sink = {want = 0, m = setmetatable({gate = fluid}, {__index = pick.m})}
          w.sinks[pick.name] = sink
          say("overflow", fluid .. " is full; answer: " .. pick.name)
        end
        if sink.want <= #(w.lines[pick.name] or {}) and sink.want < 60 then sink.want = sink.want + 1 end
      elseif not job and can_build("storage-tank") then
        say("overflow", fluid .. " is full; answer: another tank")
        set_job{what = "tank " .. fluid, items = {["storage-tank"] = 1}, w = w, x = at.x, y = at.y, secs = 5, fn = function() w.tanks[fluid] = (w.tanks[fluid] or 0) + 1 end}
      end
    end
  end
  w.full = {}
end

------------------------------------------------------------------ research
local goals = {}
local function ancestors(name, out, seen)
  if seen[name] then return end
  seen[name] = true
  local t = F.technologies[name]
  local list = {}
  for p, q in pairs(t.prerequisites) do list[#list + 1] = {p, q.research_unit_count or 0} end
  table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end return a[1] < b[1] end)
  for _, p in ipairs(list) do ancestors(p[1], out, seen) end
  out[#out + 1] = name
end
local function next_tech()
  for _, name in ipairs(goals) do
    local t = F.technologies[name]
    if not t.researched then
      local ready = true
      for _, p in pairs(t.prerequisites) do if not p.researched then ready = false end end
      if ready then return t end
    end
  end
end
local function trigger_done(t)
  local g = t.prototype.research_trigger
  if not g then return false end
  if g.type == "craft-item" then
    local name = type(g.item) == "table" and g.item.name or g.item
    local made = F.get_item_production_statistics(N.s).get_input_count(name) + (crafted[name] or 0)
    if made >= (g.count or 1) then return true end
    local hand = false
    for _, r in pairs(by_product[name] or {}) do if F.recipes[r].enabled and by_hand(info[r]) then hand = true end end
    if not hand then N.goal = {[name] = g.count or 1} elseif not job then
      set_job{what = "trigger " .. name, items = {[name] = math.min(g.count or 1, 50)}, w = N, x = at.x, y = at.y, secs = 1, fn = function() add(N, name, math.min(g.count or 1, 50)) crafted[name] = (crafted[name] or 0) + (g.count or 1) end}
    end
    return false
  end
  if g.type == "mine-entity" then
    -- The player walks there and mines one by hand.
    local name = g.entities and (g.entities[1].name or g.entities[1]) or g.entity
    local p = N.patches[name] and N.patches[name][1]
    if p and not job then set_job{what = "visit " .. name, items = {}, w = N, x = p.x, y = p.y, secs = 10, fn = function() t.researched = true end} end
    return false
  end
  return false
end
local last_research = 0
local function step_research()
  N.goal = nil
  if target and target.researched then target = nil end
  if not target then
    local t = next_tech()
    if not t then say("GOAL", "every goal is researched") CFG.finish = CFG.finish or now + 60 target = nil return end
    if t.research_unit_count and t.research_unit_count > 0 and not t.prototype.research_trigger then
      target = t
      F.add_research(t)
      say("start", t.name .. " x" .. t.research_unit_count)
    else
      N.trigger = t
      if trigger_done(t) then t.researched = true end
    end
  end
end

------------------------------------------------------------------ report
local function top(list, n)
  local t = {}
  for k, v in pairs(list) do t[#t + 1] = {k, v} end
  table.sort(t, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
  local out = {}
  for i = 1, math.min(n, #t) do out[i] = t[i][1] .. "=" .. string.format("%.0f", t[i][2]) end
  return table.concat(out, " ")
end
local ST = defines.entity_status
local function report(w)
  local machines, kinds = 0, 0
  for _, list in pairs(w.lines) do kinds = kinds + 1 machines = machines + #list end
  local watts, load = 0, {}
  for _, d in pairs(w.districts) do watts = watts + d.load load[#load + 1] = d.tier .. ":" .. string.format("%.1f/%.1f", d.load / 1e6, d.gens * 1.8) end
  local short = {}
  for item in pairs(w.need) do if item ~= "water" and (w.pool[item] or 0) < 3 then short[item] = w.need[item] * 60 end end
  say("report", w.name .. " machines " .. machines .. " in " .. kinds .. " lines, drills " .. #w.miners .. ", labs " .. #w.labs .. ", networks " .. table.concat(load, " ") ..
    " MW, pollution " .. string.format("%.0f", game.get_pollution_statistics(w.s).input_counts and util.sum(game.get_pollution_statistics(w.s).input_counts) or 0) ..
    ", low power " .. (w.low or 0) .. ", stopped " .. (w.stopped or 0) .. ", idle " .. (w.idle or 0) ..
    ", job " .. (job and job.what or "none") .. ", research " .. (target and target.name .. string.format(" %.0f%%", F.research_progress * 100) or "none"))
  local lost = {} for item in pairs(w.missing or {}) do lost[#lost + 1] = item end table.sort(lost)
  local rate, busy, state = {}, {}, {}
  for item, n in pairs(w.made) do rate[item] = (n - (w.before and w.before[item] or 0)) / 10 end
  w.before = {} for item, n in pairs(w.made) do w.before[item] = n end
  for name, list in pairs(w.lines) do
    local seen, work = 0, 0
    for _, m in pairs(list) do seen = seen + (m.seen2 or 0) work = work + (m.work2 or 0) m.seen2, m.work2 = 0, 0 end
    local st = {}
    for _, m in pairs(list) do if not m.dead and m.e.valid then local name = m.e.disabled_by_script and "stopped by mod" or "none" for k, v in pairs(ST) do if v == m.e.status and name == "none" then name = k end end st[name .. "@" .. (m.d and m.d.id or 0)] = (st[name .. "@" .. (m.d and m.d.id or 0)] or 0) + 1 end end
    state[#state + 1] = name .. " (" .. top(st, 3) .. ")"
    if seen > 0 then busy[#busy + 1] = name .. " " .. #list .. "x" .. string.format("%.0f%%", 100 * work / seen) end
  end
  table.sort(busy)
  local dig = {}
  for _, m in pairs(w.miners) do
    local t = dig[m.item] or {n = 0, dead = 0, st = {}} dig[m.item] = t
    if m.dead then t.dead = t.dead + 1 else t.n = t.n + 1 local name = "none" if m.e.valid then for k, v in pairs(ST) do if v == m.e.status then name = k end end end t.st[name] = (t.st[name] or 0) + 1 end
  end
  local lines = {} for item, t in pairs(dig) do lines[#lines + 1] = item .. " " .. t.n .. " (" .. top(t.st, 3) .. (t.dead > 0 and " used up=" .. t.dead or "") .. ")" end table.sort(lines)
  say("drills", table.concat(lines, ", "))
  say("state", table.concat(state, ", "))
  say("rate", top(rate, 30))
  say("busy", table.concat(busy, ", "))
  say("short", top(short, 10) .. (#lost > 0 and " | no recipe for " .. table.concat(lost, " ") or ""))
  w.low, w.stopped, w.idle = 0, 0, 0
end
local function finish(why)
  say("END", why)
  say("waits", top(waits, 40))
  say("spent", top(spent, 40))
  local made = {}
  for k, v in pairs(N.made) do made[k] = v end
  say("made", top(made, 200))
  local stock = {}
  for k, v in pairs(N.pool) do if not N.need[k] or v > 3 * cap(N, k) then stock[k] = v end end
  say("surplus", top(N.surplus, 40))
  say("leftover", top(stock, 60))
  log("PT DONE")
  CFG.over = true
end

------------------------------------------------------------------ boost what stays short although its machines run
local function correct(w)
  for item, rate in pairs(w.need) do
    local rec = w.best[item]
    local list = rec and w.lines[rec]
    if list and (w.pool[item] or 0) < 2 then
      local seen, work = 0, 0
      for _, m in pairs(list) do seen = seen + (m.seen or 0) work = work + (m.work or 0) m.seen, m.work = 0, 0 end
      if seen > 20 and work / seen > 0.9 and line_rate(w, rec) >= (w.runs[rec] or 0) * 0.95 then w.boost[item] = math.min(1.7, (w.boost[item] or 1) * 1.2) end
    end
    if w.raw[item] and (w.pool[item] or 0) < 2 and mine_rate(w, item) >= rate * 0.95 and item ~= "water" then w.boost[item] = math.min(1.7, (w.boost[item] or 1) * 1.15) end
    if w.boost[item] and (w.pool[item] or 0) > 0.6 * cap(w, item) then w.boost[item] = math.max(1, w.boost[item] * 0.92) end
  end
end

local function setup()
  R, E, I = prototypes.recipe, prototypes.entity, prototypes.item
  F, W = game.forces.player, {}
  read_prototypes()
  local s = game.surfaces.nauvis
  local settings = s.map_gen_settings
  s.request_to_generate_chunks({0, 0}, CFG.radius) s.force_generate_chunk_requests()
  if not CFG.biters then for _, e in pairs(s.find_entities_filtered{force = "enemy"}) do e.destroy() end end
  game.map_settings.enemy_expansion.enabled = false
  N = new_world(s)
  N.floor = "landfill"
  N.miners, N.machines, N.labs, N.dry, N.full = {}, {}, {}, {}, {}
  N.pool = {["iron-plate"] = 8, wood = 1, ["burner-mining-drill"] = 1, ["stone-furnace"] = 1}
  find_patches(N)
  read_raw(N)
  local t = {}
  for name, list in pairs(N.patches) do t[#t + 1] = name .. " " .. math.floor(list[1].d) .. " tiles " .. string.format("%.0fk", list[1].sum / 1000) .. " x" .. #list end
  table.sort(t)
  say("map", table.concat(t, ", "))
  local seen = {}
  for _, name in ipairs(CFG.goals) do if F.technologies[name] then ancestors(name, goals, seen) end end
  say("goals", #goals .. " technologies")
  price(N)
end

script.on_init(function() end)
script.on_event(defines.events.on_research_finished, function(event)
  if not N or CFG.over then return end
  local t = event.research
  say("DONE", t.name .. " networks " .. #N.districts .. " machines " .. #N.machines)
  price(N)
end)
local started
-- Attackers that reach the factory are counted and removed, as turrets would. Nests and their guards stay.
local raids = {n = 0, hour = 0, health = 0, kinds = {}, waves = 0}
local function defend(w)
  for _, u in pairs(w.s.find_entities_filtered{type = "unit", force = "enemy"}) do
    local c = u.commandable
    if c and (c.parent_group or c.has_command and c.command and c.command.type ~= defines.command.wander) and w.s.count_entities_filtered{position = u.position, radius = 30, force = "player", limit = 1} > 0 then
      raids.n = raids.n + 1 raids.hour = raids.hour + 1 raids.health = raids.health + u.health raids.kinds[u.name] = (raids.kinds[u.name] or 0) + 1 u.destroy()
    end
  end
  if now % 36000 < 600 then
    say("raids", string.format("attackers in ten minutes %d, so far %d with %.0f health, evolution %.2f, kinds %s", raids.hour, raids.n, raids.health, F.get_evolution_factor(w.s), serpent.line(raids.kinds))) raids.hour = 0
  end
end
script.on_event(defines.events.on_tick, function(event)
  if CFG.over then return end
  now = event.tick
  if not started then started = true setup() end
  local list = N.machines
  for k = now % 60 + 1, #list, 60 do if not list[k].dead then serve(N, list[k]) end end
  if now % 60 == 7 then
    for _, b in pairs(N.boilers or {}) do
      if b.valid then
        b.insert_fluid{name = "water", amount = 200}
        local fuel = b.get_fuel_inventory()
        if fuel.get_item_count("coal") < 5 and (N.pool.coal or 0) >= 5 then take(N, "coal", fuel.insert{name = "coal", count = 5}) end
      end
    end
  end
  if now % 30 == 11 then
    step_job(N, 0.5)
    step_hand(N, 0.5)
  end
  if now % 60 == 23 then
    step_research()
    if not job then plan(N) decide(N) end
  end
  if now % 600 == 31 then plan(N) relieve(N) end
  if now % 7200 == 37 then correct(N) end
  if now % 36000 == 41 then report(N) end
  if CFG.biters and now % 600 == 53 then defend(N) end
  if CFG.finish and now >= CFG.finish then report(N) finish("goals reached") end
  if now >= CFG.limit then report(N) finish("time is up") end
end)
