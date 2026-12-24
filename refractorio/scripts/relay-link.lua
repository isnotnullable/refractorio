-- Shared by the platform relay and the beams: records of the interfaces that hold their energy, and what they display.
local shared = require("shared")
local stops = require("scripts.stops")

local link = {}
link.period_ticks = 60
link.period = link.period_ticks / 60
assert(link.period_ticks % shared.link_interval == 0)

-- A receiver takes no more in one slice than it gives out in that time. Its quality would speed up the engine's side.
local most = {["ds-relay-receiver"] = shared.relay.receiver_mw * 1e6 * shared.link_interval / 60, ["ds-beam-receiver"] = shared.beam.receiver_mw * 1e6 * shared.link_interval / 60}
local function space(entity) return math.min(most[entity.name], math.max(0, entity.electric_buffer_size - entity.energy)) end

function link.record(entity, planet)
  entity.energy = 0
  return {entity = entity, planet = planet, moved = 0, average = 0, surface = entity.surface.index, x = entity.position.x, y = entity.position.y}
end

-- Joules that a list of interfaces can still take.
function link.room(records)
  local room = 0
  for _, record in pairs(records) do
    if record.entity.valid then room = room + space(record.entity) end
  end
  return room
end

-- Spread energy over a list by the room each has. `room` is what link.room gave.
function link.fill(records, energy, room)
  if room <= 0 then return end
  local share = math.min(1, energy / room)
  for _, record in pairs(records) do
    local entity = record.entity
    if entity.valid then
      local given = space(entity) * share
      entity.energy = entity.energy + given
      record.moved = record.moved + given
    end
  end
end

-- Watts moved since the last call.
function link.average(record)
  record.average, record.moved = record.moved / link.period, 0
  return record.average
end

function link.megawatts(watts) return string.format(watts < 9.95e6 and "%.1f" or "%.0f", watts / 1e6) end
function link.thousands(number)
  local text = string.format("%d", number)
  local count
  repeat text, count = text:gsub("^(%d+)(%d%d%d)", "%1,%2") until count == 0
  return text
end

-- Writes a status only when it differs from the last one, and never over the reason a machine was stopped for.
function link.show(record, diode, key, label)
  if stops.is_stopped(record.entity) then record.shown = nil return end
  if record.shown == key and record.entity.custom_status then return end
  record.shown = key
  record.entity.custom_status = {diode = diode, label = label}
end

return link
