-- The gate itself: bank, feeders, openings, crossings, breaking and repair. One record for each force.
-- Every action returns true, or false and a reason to show.
local shared = require("shared")
local gate = shared.gate
local stops = require("scripts.stops")
local modifiers = require("scripts.gate-modifiers")
local dimensions = require("scripts.dimensions")
local core = {}

local function no(key, ...) return false, {"ds-gate-reason." .. key, ...} end

function core.init()
  storage.gate = storage.gate or {forces = {}, feeders = {}, ports = {}, surplus = {}, deaths = {}, panels = {}}
  -- A save remembers which technologies are open to research. What was researched stays.
  for _, force in pairs(game.forces) do
    for name in pairs(shared.beyond_technologies) do
      local technology = force.technologies[name]
      if not technology.researched then technology.enabled = shared.beyond end
    end
  end
end

function core.state(force)
  local forces = storage.gate.forces
  if not forces[force.index] then
    forces[force.index] = {bank = 0, feed = 0, count = {sc = 0, nb = 0}, broken = false, lined = false, igniter = false, sway = {}, dims = {}, order = {}}
  end
  return forces[force.index]
end

function core.gate_of(force)
  local entity = core.state(force).entity
  return entity and entity.valid and entity or nil
end

function core.near(a, b, range)
  if a.surface_index ~= b.surface_index then return false end
  local dx, dy = a.position.x - b.position.x, a.position.y - b.position.y
  return dx * dx + dy * dy <= range * range
end

-- Until 0.3 a gate only stands there. A force that opened a dimension in 0.2.0 still needs the bank for its crossings.
function core.charges(st) return shared.beyond or #st.order > 0 end

------------------------------------------------------------------ building
function core.on_built(entity)
  local s = storage.gate
  if gate.feeders[entity.name] then
    -- Better quality draws faster, and that would burn the line. With room for just one visit's worth it still averages its rating.
    if entity.quality.level > 0 then entity.electric_buffer_size = gate.feeders[entity.name].watts * gate.interval / 60 end
    s.feeders[entity.unit_number] = {entity = entity}
    core.link_feeders()
    return true
  end
  if entity.name ~= "ds-gate" then return false end
  local st = core.state(entity.force)
  if st.entity and st.entity.valid and st.entity ~= entity then
    -- Taken away on the next beat, because other parts still have to hear about it.
    s.surplus[#s.surplus + 1] = entity
    return false
  end
  st.entity, st.unit = entity, entity.unit_number
  st.home = {surface = entity.surface, position = entity.position}
  core.link_feeders()
  return true
end

function core.on_removed(unit)
  storage.gate.feeders[unit] = nil
  for _, st in pairs(storage.gate.forces) do
    if st.unit == unit then st.entity, st.unit, st.bank, st.feed = nil, nil, 0, 0 end
  end
end

local function clear_surplus()
  local s = storage.gate
  if not next(s.surplus) then return end
  for _, entity in pairs(s.surplus) do
    if entity.valid then
      entity.force.print({"ds-gate-message.one-gate"})
      entity.surface.spill_item_stack{position = entity.position, stack = {name = "ds-gate", count = 1, quality = entity.quality.name}, force = entity.force, allow_belts = false}
      entity.destroy()
    end
  end
  s.surplus = {}
end

------------------------------------------------------------------ bank
function core.leak_rate(st) return (st.lined and gate.lined_leak or gate.leak) / 60 end

function core.link_feeders()
  for unit, feeder in pairs(storage.gate.feeders) do
    local entity = feeder.entity
    if not entity.valid then storage.gate.feeders[unit] = nil
    else
      local target = core.gate_of(entity.force)
      local waits = not core.charges(core.state(entity.force))
      feeder.linked = not waits and target ~= nil and core.near(entity, target, gate.feeder_range)
      if not stops.is_stopped(entity) then
        entity.custom_status = {diode = feeder.linked and defines.entity_status_diode.green or defines.entity_status_diode.yellow,
          label = feeder.linked and {"ds-gate-status.charging"} or waits and {"ds-gate-status.waits"} or {"ds-gate-status.no-gate", gate.feeder_range}}
      end
    end
  end
end

-- Feeders fill from their lines by themselves; this empties them into the bank.
function core.charge()
  clear_surplus()
  local s, seconds = storage.gate, gate.interval / 60
  local got, count = {}, {}
  for unit, feeder in pairs(s.feeders) do
    local entity = feeder.entity
    if not entity.valid then s.feeders[unit] = nil
    elseif feeder.linked and core.charges(core.state(entity.force)) and not stops.is_stopped(entity, "voltage") then
      local index, kind = entity.force_index, gate.feeders[entity.name]
      -- More than its rating in one go is what it had stored before it was linked.
      got[index] = (got[index] or 0) + math.min(entity.energy, kind.watts * seconds)
      entity.energy = 0
      count[index] = count[index] or {sc = 0, nb = 0}
      count[index][kind.key] = count[index][kind.key] + 1
    end
  end
  for index, st in pairs(s.forces) do
    local income = got[index] or 0
    st.bank = math.max(0, st.bank * (1 - core.leak_rate(st) * seconds)) + income
    st.feed = st.feed * 0.75 + income / seconds * 0.25 -- smoothed, for show
    if income == 0 and st.feed < 1e5 or not core.charges(st) then st.feed = 0 end
    st.count = count[index] or {sc = 0, nb = 0}
  end
end

------------------------------------------------------------------ prices
function core.next_base(st) return gate.opening[#st.order + 1] end

function core.crossing(dimension) return dimension.price * gate.crossing_share end

-- Parts of any quality do.
local function held(entity, name)
  local count = 0
  if entity and entity.valid then for quality in pairs(prototypes.quality) do count = count + entity.get_item_count{name = name, quality = quality} end end
  return count
end
core.held = held
local function take(entity, name, count)
  local left = count
  for quality in pairs(prototypes.quality) do
    if left > 0 then left = left - entity.remove_item{name = name, quality = quality, count = left} end
  end
  return count - left
end

local function igniters(force)
  local entity = core.gate_of(force)
  return held(entity, "ds-gate-igniter")
end

-- What the next opening costs with the elements and the igniter chosen now.
function core.price(force)
  local st = core.state(force)
  local base = core.next_base(st)
  if not base then return nil end
  local extra = 1
  for _, key in pairs(st.sway) do extra = extra + gate.sway_by_key[key].price end
  local lit = st.igniter and igniters(force) > 0
  return base * extra * (lit and 1 - gate.igniter_discount or 1), lit
end

-- Fewest feeders of one kind whose power is more than the leak at a given charge.
function core.feeders_needed(st, charge, name) return math.floor(charge * core.leak_rate(st) / gate.feeders[name].watts + 1e-9) + 1 end

-- Seconds until the bank holds a charge at the present feed, or nil if it never will.
function core.time_to(st, charge)
  if st.bank >= charge then return 0 end
  local rate = core.leak_rate(st)
  local level = st.feed / rate
  if level <= charge then return nil end
  return math.log((level - st.bank) / (level - charge)) / rate
end

-- The chance that a return breaks the gate: the share of its price that the bank lacks.
function core.break_chance(st, dimension)
  if st.broken then return 0 end
  return math.max(0, 1 - st.bank / core.crossing(dimension))
end

------------------------------------------------------------------ choices
function core.discovered(force, key)
  local technology = force.technologies["ds-discovered-" .. key]
  return technology ~= nil and technology.researched
end

function core.element(st)
  if st.element and not st.dims[st.element] then return st.element end
  for _, key in ipairs(gate.elements) do if not st.dims[key] then return key end end
end

function core.choose(force, element)
  if not gate.ores[element] then return no("no-element") end
  local st = core.state(force)
  if st.dims[element] then return no("opened-before", {"item-name.ds-" .. element}) end
  st.element = element
  return true
end

function core.toggle_sway(force, key)
  if not gate.sway_by_key[key] then return no("no-element") end
  local st = core.state(force)
  for index, chosen in ipairs(st.sway) do if chosen == key then table.remove(st.sway, index) return true end end
  if not core.discovered(force, key) then return no("not-discovered", {"ds-element-name." .. key}) end
  if #st.sway >= gate.most_sway then return no("sway-full", gate.most_sway) end
  st.sway[#st.sway + 1] = key
  return true
end

function core.use_igniter(force, wanted) core.state(force).igniter = wanted and true or false return true end

function core.odds(force) return modifiers.odds(core.state(force).sway, dimensions.enemies()) end

------------------------------------------------------------------ opening
function core.can_open(force)
  local st = core.state(force)
  if not core.gate_of(force) then return no("no-gate") end
  if not shared.beyond then return no("later") end
  if st.broken then return no("broken") end
  local price = core.price(force)
  if not price then return no("all-open") end
  if st.bank < price then return no("bank", string.format("%.2f", price / 1e12)) end
  return true
end

-- Makes a dimension with known modifiers and books it. Openings end here.
function core.add_dimension(force, element, roll)
  local st = core.state(force)
  local names = {}
  for _, kind in ipairs({"good", "bad"}) do for _, name in ipairs(roll[kind]) do names[#names + 1] = name end end
  local surface_name = "ds-dimension-" .. element
  if game.surfaces[surface_name] then surface_name = surface_name .. "-" .. force.index end
  local surface = dimensions.create(surface_name, names, math.random(1, 2147483647))
  surface.localised_name = {"ds-gate-dimension." .. element}
  for _, other in pairs(game.forces) do if other ~= force then other.set_surface_hidden(surface, true) end end
  st.dims[element] = {element = element, surface = surface, good = roll.good, bad = roll.bad, names = names, price = core.next_base(st) or gate.opening[#gate.opening]}
  st.order[#st.order + 1] = element
  return st.dims[element]
end

function core.open(force)
  local ok, reason = core.can_open(force)
  if not ok then return false, reason end
  local st, element = core.state(force), core.element(core.state(force))
  local price, lit = core.price(force)
  if lit then take(st.entity, "ds-gate-igniter", 1) end
  st.bank = st.bank - price
  core.add_dimension(force, element, modifiers.roll(st.sway, dimensions.enemies()))
  st.element, st.sway, st.igniter = nil, {}, false
  return true
end

-- New dimensions are finished once their land is there.
function core.settle()
  for index, st in pairs(storage.gate.forces) do
    for position = #st.order, 1, -1 do
      local d = st.dims[st.order[position]]
      if not d.surface.valid then
        -- Deleted by someone else. Its place in the price list opens again.
        st.dims[d.element] = nil
        table.remove(st.order, position)
      elseif not d.ready and dimensions.has_land(d.surface) then
        local force = game.forces[index]
        d.arrival = dimensions.furnish(d.surface, force, d.element, d.names)
        d.ready = true
        force.print({"ds-gate-message.open", {"ds-gate-dimension." .. d.element},
          modifiers.line(d.good[1]), modifiers.line(d.good[2] or d.good[1]), modifiers.line(d.good[3] or d.good[1]), modifiers.line(d.bad[1]), modifiers.line(d.bad[2] or d.bad[1])})
      end
    end
  end
end

-- The dimension a surface belongs to, with the record of its force.
function core.dimension_at(surface_index)
  for index, st in pairs(storage.gate.forces) do
    for _, d in pairs(st.dims) do if d.surface.valid and d.surface.index == surface_index then return d, st, game.forces[index] end end
    -- Doubles left over when forces merged: only the way home still works there.
    for _, d in pairs(st.doubles or {}) do if d.surface.valid and d.surface.index == surface_index then return d, st, game.forces[index] end end
  end
end

------------------------------------------------------------------ crossing
local rideable = {["car"] = true, ["spider-vehicle"] = true}

-- A free place for a traveller beside a gate. The gate is 12 tiles wide.
local function landing(surface, centre, name)
  surface.request_to_generate_chunks(centre, 1)
  if not surface.is_chunk_generated({math.floor(centre.x / 32), math.floor(centre.y / 32)}) then surface.force_generate_chunk_requests() end
  return surface.find_non_colliding_position(name, {centre.x, centre.y + 9}, 40, 0.5)
end

-- `traveller` is an entity, or a player with nothing to ride and no body of its own.
local function move(traveller, surface, centre)
  local is_player = traveller.object_name == "LuaPlayer"
  local spot = landing(surface, centre, is_player and "character" or traveller.name)
  return spot ~= nil and traveller.teleport(spot, surface)
end

local function home_spot(force)
  local st = core.state(force)
  local entity = core.gate_of(force)
  if entity then return entity.surface, entity.position end
  if st.home and st.home.surface.valid then return st.home.surface, st.home.position end
  local nauvis = game.surfaces.nauvis or game.surfaces[1]
  return nauvis, force.get_spawn_position(nauvis)
end

function core.can_leave(force, element)
  local st = core.state(force)
  local d = st.dims[element]
  if not core.gate_of(force) then return no("no-gate") end
  if not d then return no("not-open") end
  if not d.ready then return no("forming") end
  if st.broken then return no("broken") end
  if st.bank < core.crossing(d) then return no("bank", string.format("%.2f", core.crossing(d) / 1e12)) end
  return true
end

-- From the gate into a dimension.
function core.leave(traveller, force, element)
  local ok, reason = core.can_leave(force, element)
  if not ok then return false, reason end
  local st = core.state(force)
  local d = st.dims[element]
  if not move(traveller, d.surface, {x = 0, y = 0}) then return no("no-room") end
  st.bank = st.bank - core.crossing(d)
  return true
end

-- From a dimension to the gate. Always works; an empty bank may break the gate.
function core.come_home(traveller, force)
  local d, st, owner = core.dimension_at(traveller.object_name == "LuaPlayer" and traveller.physical_surface_index or traveller.surface_index)
  if not d or owner ~= force then return no("not-open") end
  if not move(traveller, home_spot(force)) then return no("no-room") end
  local price, chance = core.crossing(d), core.break_chance(st, d)
  st.bank = math.max(0, st.bank - price)
  if chance > 0 and math.random() < chance then
    st.broken = true
    force.print({"ds-gate-message.broke", string.format("%.0f", chance * 100)})
  end
  return true
end

-- What moves when a player crosses: the vehicle with everyone in it, the body, or the player.
function core.travel(player, force, element)
  if not (player.valid and player.connected) or player.force ~= force then return false end
  if player.controller_type == defines.controllers.remote then player.exit_remote_view() end
  local post
  if element then post = core.gate_of(force)
  else
    local d = core.dimension_at(player.physical_surface_index)
    post = d and d.arrival
  end
  if not (post and post.valid and player.physical_surface_index == post.surface_index) then return no("too-far") end
  local dx, dy = player.physical_position.x - post.position.x, player.physical_position.y - post.position.y
  if dx * dx + dy * dy > gate.reach * gate.reach then return no("too-far") end
  local vehicle = player.physical_vehicle
  if vehicle and not rideable[vehicle.type] then return no("vehicle") end
  local traveller = vehicle or player
  if element then return core.leave(traveller, force, element) end
  return core.come_home(traveller, force)
end

------------------------------------------------------------------ parts in the gate's own storage
function core.missing_parts(force)
  local entity, missing = core.gate_of(force), {}
  for _, part in ipairs(gate.repair) do
    local short = part[2] - held(entity, part[1])
    if short > 0 then missing[#missing + 1] = {part[1], short} end
  end
  return missing
end

function core.repair(force)
  local st, entity = core.state(force), core.gate_of(force)
  if not entity then return no("no-gate") end
  if not st.broken then return no("not-broken") end
  if #core.missing_parts(force) > 0 then return no("parts") end
  for _, part in ipairs(gate.repair) do take(entity, part[1], part[2]) end
  st.broken = false
  return true
end

function core.line(force)
  local st, entity = core.state(force), core.gate_of(force)
  if not entity then return no("no-gate") end
  if st.lined then return no("lined") end
  if take(entity, "ds-gate-lining", 1) == 0 then return no("no-lining") end
  st.lined = true
  return true
end

------------------------------------------------------------------ deaths and forces
function core.on_death(event)
  local player = game.get_player(event.player_index)
  if not player then return end
  storage.gate.deaths[player.index] = core.dimension_at(player.physical_surface_index) and player.physical_surface_index or nil
end

-- Where someone who died on a surface comes back, if that surface is a dimension.
function core.respawn_place(surface_index)
  local d = core.dimension_at(surface_index)
  if not (d and d.ready) then return nil end
  return d.surface, landing(d.surface, {x = 0, y = 0}, "character")
end

function core.on_respawn(event)
  local died_on = storage.gate.deaths[event.player_index]
  storage.gate.deaths[event.player_index] = nil
  if not died_on then return end
  local surface, spot = core.respawn_place(died_on)
  local player = game.get_player(event.player_index)
  if surface and spot and player then player.teleport(spot, surface) end
end

function core.on_force_created(event)
  for _, st in pairs(storage.gate.forces) do
    for _, d in pairs(st.dims) do if d.surface.valid then event.force.set_surface_hidden(d.surface, true) end end
  end
end

function core.on_forces_merged(event)
  local forces = storage.gate.forces
  local from, into = forces[event.source_index], core.state(event.destination)
  if not from then return end
  if not (into.entity and into.entity.valid) then
    into.entity, into.unit, into.home, into.bank, into.broken = from.entity, from.unit, from.home or into.home, from.bank, from.broken
  elseif from.entity and from.entity.valid then
    storage.gate.surplus[#storage.gate.surplus + 1] = from.entity
  end
  into.lined = into.lined or from.lined
  for _, element in ipairs(from.order) do
    if not into.dims[element] then into.dims[element] = from.dims[element] into.order[#into.order + 1] = element
    else into.doubles = into.doubles or {} table.insert(into.doubles, from.dims[element]) end
  end
  for _, d in pairs(from.doubles or {}) do into.doubles = into.doubles or {} table.insert(into.doubles, d) end
  for _, element in ipairs(into.order) do
    if into.dims[element].surface.valid then event.destination.set_surface_hidden(into.dims[element].surface, false) end
  end
  forces[event.source_index] = nil
end

return core
