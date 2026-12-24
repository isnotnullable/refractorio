-- The platform relay: ground stations send power up to relays on platforms parked at their planet, and those
-- send it down to receivers anywhere on it. What the platform itself uses comes out of the relay first.
local shared = require("shared")
local stops = require("scripts.stops")
local link = require("scripts.relay-link")

local relay = {}
local kinds = {["ds-relay-ground-station"] = "stations", ["ds-relay-receiver"] = "receivers"}
for name in pairs(shared.relay_loss) do kinds[name] = "relays" end
local most = shared.relay.relay_mw * 1e6 * shared.link_interval / 60 -- joules a relay takes up in one slice

function relay.init()
  storage.relay = storage.relay or {stations = {}, receivers = {}, relays = {}, planets = {}, parked = {}}
end

function relay.names()
  local names = {}
  for name in pairs(kinds) do names[#names + 1] = name end
  return names
end

-- Where a platform stands still, or nil in flight.
local function parked_at(entity)
  local platform = entity.surface.platform
  local location = platform and platform.space_location
  return location and location.name
end

-- Groups of what stands on and over each planet, and the places where a relay is parked.
function relay.rebuild()
  local r = storage.relay
  r.planets, r.parked = {}, {}
  for _, kind in pairs({"stations", "relays", "receivers"}) do
    for unit, record in pairs(r[kind]) do
      local entity = record.entity
      if not entity.valid then r[kind][unit] = nil
      else
        if kind == "relays" then
          record.planet = parked_at(entity)
          if record.planet then r.parked[entity.force.index .. "/" .. record.planet] = true end
        end
        if record.planet then
          local key = entity.force.index .. "/" .. record.planet
          local group = r.planets[key]
          if not group then group = {stations = {}, relays = {}, receivers = {}} r.planets[key] = group end
          table.insert(group[kind], record)
        end
      end
    end
  end
end

function relay.is_parked(force, location) return storage.relay.parked[force.index .. "/" .. location] == true end

local function send_down(group)
  local room = link.room(group.receivers)
  if room <= 0 then return end
  local arriving = 0
  for _, record in pairs(group.relays) do
    if record.entity.valid then arriving = arriving + record.entity.energy * (1 - record.loss) end
  end
  if arriving <= 0 then return end
  local share = math.min(1, room / arriving)
  for _, record in pairs(group.relays) do
    if record.entity.valid then
      local used = record.entity.energy * share
      record.entity.energy = record.entity.energy - used
      record.down = record.down + used
    end
  end
  link.fill(group.receivers, arriving * share, room)
end

local function send_up(group)
  local ready, wanted = 0, 0
  for _, record in pairs(group.stations) do
    record.ready = record.entity.valid and not stops.is_stopped(record.entity) and math.min(record.entity.energy, most) or 0
    ready = ready + record.ready
  end
  if ready <= 0 then return end
  for _, record in pairs(group.relays) do
    local entity = record.entity
    record.wanted = entity.valid and math.min(most, math.max(0, entity.electric_buffer_size - entity.energy) / (1 - record.loss)) or 0
    wanted = wanted + record.wanted
  end
  if wanted <= 0 then return end
  local moved = math.min(ready, wanted)
  for _, record in pairs(group.stations) do
    if record.ready > 0 then
      local used = record.ready * moved / ready
      record.entity.energy = record.entity.energy - used
      record.moved = record.moved + used
    end
  end
  for _, record in pairs(group.relays) do
    if record.wanted > 0 then
      local given = record.wanted * moved / wanted * (1 - record.loss)
      record.entity.energy = record.entity.energy + given
      record.moved = record.moved + given
    end
  end
end

-- Down before up: in between, the platform's own machines can draw on the relay.
function relay.transfer()
  for _, group in pairs(storage.relay.planets) do
    if #group.relays > 0 then
      if #group.receivers > 0 then send_down(group) end
      if #group.stations > 0 then send_up(group) end
    end
  end
end

function relay.show_states()
  local r = storage.relay
  local green, yellow = defines.entity_status_diode.green, defines.entity_status_diode.yellow
  local function state(record, kind)
    local group = record.planet and r.planets[record.entity.force.index .. "/" .. record.planet]
    local watts = link.average(record)
    local text = link.megawatts(watts)
    if kind == "relays" then
      local down = link.megawatts(record.down / link.period)
      record.down = 0
      if not record.planet then link.show(record, yellow, "f", {"ds-relay.in-flight"})
      elseif #group.stations == 0 then link.show(record, yellow, "n", {"ds-relay.no-station"})
      else link.show(record, green, text .. "/" .. down, {"ds-relay.relaying", text, down}) end
    elseif not record.planet then link.show(record, yellow, "np", {"ds-relay.no-planet"})
    elseif #group.relays == 0 then link.show(record, yellow, "nr", {"ds-relay.no-relay"})
    elseif kind == "stations" then link.show(record, green, "s" .. text, {"ds-relay.sending", text})
    else link.show(record, green, "r" .. text, {"ds-relay.receiving", text}) end
  end
  for _, kind in pairs({"stations", "relays", "receivers"}) do
    for _, record in pairs(r[kind]) do if record.entity.valid then state(record, kind) end end
  end
end

function relay.on_built(entity)
  local kind = kinds[entity.name]
  if not kind then return false end
  local planet = entity.surface.planet
  local record = link.record(entity, planet and planet.name)
  if kind == "relays" then record.loss, record.down = shared.relay_loss[entity.name], 0 end
  storage.relay[kind][entity.unit_number] = record
  relay.rebuild()
  return true
end

function relay.on_removed(unit)
  local r = storage.relay
  for _, kind in pairs({"stations", "relays", "receivers"}) do
    if r[kind][unit] then r[kind][unit] = nil relay.rebuild() return end
  end
end

return relay
