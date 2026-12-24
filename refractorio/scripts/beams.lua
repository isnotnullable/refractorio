-- Power that leaves a planet: beams to other planets, and the relay over a platform (scripts/relay.lua).
-- Both move energy by script between the buffers of electric interfaces, a slice every shared.link_interval ticks.
local shared = require("shared")
local stops = require("scripts.stops")
local relay = require("scripts.relay")
local link = require("scripts.relay-link")

local beams = {}
local spec = shared.beam
local FRAME = "ds-beam-window"

function beams.init()
  relay.init()
  storage.beams = storage.beams or {transmitters = {}, receivers = {}, planets = {}, open = {}}
end

function beams.names()
  local names = relay.names()
  names[#names + 1] = "ds-beam-receiver"
  for name in pairs(spec.transmitters) do names[#names + 1] = name end
  return names
end

------------------------------------------------------------------ distance
-- Shortest route between two planets along the space connections. Follows from the prototypes alone, so it is not saved.
local routes = {}
function beams.distance(from, to)
  if not routes[from] then
    local best, changed = {[from] = 0}, true
    while changed do
      changed = false
      for _, connection in pairs(prototypes.space_connection) do
        local a, b, length = connection.from.name, connection.to.name, connection.length
        if best[a] and best[a] + length < (best[b] or math.huge) then best[b] = best[a] + length changed = true end
        if best[b] and best[b] + length < (best[a] or math.huge) then best[a] = best[b] + length changed = true end
      end
    end
    routes[from] = best
  end
  return routes[from][to]
end

-- The entry of shared.beam.ranges for a pair of planets, or nil when they are too far apart.
function beams.range(from, to)
  if from == to then return nil end
  local distance = beams.distance(from, to)
  if not distance then return nil end
  if from == spec.far_planet or to == spec.far_planet then return spec.ranges[#spec.ranges] end
  for _, range in ipairs(spec.ranges) do
    if range.km and distance <= range.km then return range end
  end
end

-- Joules or watts that arrive, and the opposite question. `k` is in the same unit.
function beams.delivered(sent, k) return k * sent / (k + sent) end
function beams.needed(arriving, k) return k * arriving / (k - arriving) end

------------------------------------------------------------------ who sends where
-- Why a beam cannot run: a key of [ds-beam] in the locale, or nil.
local function obstacle(force, from, to)
  if not from then return "no-planet" end
  if not to then return "no-target" end
  local range = beams.range(from, to)
  if not range then return "too-far" end
  if not force.technologies[range.technology].researched then return "not-researched" end
  if not range.km and not relay.is_parked(force, spec.relay_at) then return "no-relay" end
  local planet = storage.beams.planets[force.index .. "/" .. to]
  if not planet or #planet.receivers == 0 then return "no-receiver" end
end

local function planet_name(name) return {"space-location-name." .. name} end

function beams.rebuild()
  local b = storage.beams
  local planets = {}
  for unit, record in pairs(b.receivers) do
    local entity = record.entity
    if not entity.valid then b.receivers[unit] = nil
    elseif record.planet then
      local key = entity.force.index .. "/" .. record.planet
      local planet = planets[key]
      if not planet then planet = {receivers = {}, pairs = {}} planets[key] = planet end
      planet.receivers[#planet.receivers + 1] = record
    end
  end
  b.planets = planets
  for unit, record in pairs(b.transmitters) do
    local entity = record.entity
    if not entity.valid then b.transmitters[unit] = nil
    else
      record.obstacle = obstacle(entity.force, record.planet, record.target)
      if not record.obstacle and not stops.is_stopped(entity) then
        local planet = planets[entity.force.index .. "/" .. record.target]
        local pair = planet.pairs[record.planet]
        if not pair then
          pair = {k = beams.range(record.planet, record.target).gw * 1e9, transmitters = {}}
          planet.pairs[record.planet] = pair
        end
        pair.transmitters[#pair.transmitters + 1] = record
      end
    end
  end
end

------------------------------------------------------------------ moving energy
local seconds = shared.link_interval / 60

function beams.transfer()
  for _, planet in pairs(storage.beams.planets) do
    if next(planet.pairs) then
      local room = link.room(planet.receivers)
      if room > 0 then
        local arriving = 0
        for _, pair in pairs(planet.pairs) do
          -- Everything the transmitters of one planet send to one target shares a curve. Their factors count by power.
          local sent, weighted = 0, 0
          for _, record in pairs(pair.transmitters) do
            local entity = record.entity
            record.ready = entity.valid and not stops.is_stopped(entity) and math.min(entity.energy, record.watts * seconds) or 0
            sent, weighted = sent + record.ready, weighted + record.ready * record.factor
          end
          pair.sent = sent
          pair.reach = sent > 0 and pair.k * seconds * weighted / sent or 0
          pair.arriving = sent > 0 and beams.delivered(sent, pair.reach) or 0
          arriving = arriving + pair.arriving
        end
        if arriving > 0 then
          -- With less room than power, every pair sends just enough for its share.
          local share = math.min(1, room / arriving)
          for _, pair in pairs(planet.pairs) do
            if pair.sent > 0 then
              local use = share < 1 and beams.needed(pair.arriving * share, pair.reach) / pair.sent or 1
              for _, record in pairs(pair.transmitters) do
                if record.ready > 0 then
                  record.entity.energy = record.entity.energy - record.ready * use
                  record.moved = record.moved + record.ready * use
                  record.arrived = (record.arrived or 0) + record.ready / pair.sent * pair.arriving * share
                end
              end
            end
          end
          link.fill(planet.receivers, arriving * share, room)
        end
      end
    end
  end
end

------------------------------------------------------------------ what the player sees
local function show_states()
  local b = storage.beams
  local green, yellow = defines.entity_status_diode.green, defines.entity_status_diode.yellow
  for _, record in pairs(b.transmitters) do
    if record.entity.valid then
      local watts, arrived = link.average(record), (record.arrived or 0)
      record.arrived = 0
      record.arrived_watts = arrived / link.period
      if record.obstacle then
        link.show(record, yellow, record.obstacle .. (record.target or ""), {"ds-beam." .. record.obstacle, record.target and planet_name(record.target) or ""})
      elseif watts > 0 then
        local out, back = link.megawatts(watts), link.megawatts(record.arrived_watts)
        link.show(record, green, "s" .. out .. "/" .. back .. record.target, {"ds-beam.sending", out, back, planet_name(record.target)})
      else
        link.show(record, green, "ready" .. record.target, {"ds-beam.ready", planet_name(record.target)})
      end
    end
  end
  local fed = {}
  for key, planet in pairs(b.planets) do fed[key] = next(planet.pairs) ~= nil end
  for _, record in pairs(b.receivers) do
    if record.entity.valid then
      local watts = link.average(record)
      local text = link.megawatts(watts)
      if not record.planet then link.show(record, yellow, "np", {"ds-beam.no-planet"})
      elseif watts > 0 then link.show(record, green, "r" .. text, {"ds-beam.receiving", text})
      elseif fed[record.entity.force.index .. "/" .. record.planet] then link.show(record, green, "i", {"ds-beam.not-needed"})
      else link.show(record, yellow, "n", {"ds-beam.no-beam"}) end
    end
  end
end

------------------------------------------------------------------ targets and the window
function beams.set_target(entity, target)
  local record = storage.beams.transmitters[entity.unit_number]
  if not record or target == record.planet then return false end
  if target and not (game.planets[target] and beams.range(record.planet or "", target)) then return false end
  record.target = target
  beams.rebuild()
  return true
end

local function status_text(record)
  local status = record.entity.custom_status
  return status and status.label or ""
end
local function row_text(record, name)
  local why = obstacle(record.entity.force, record.planet, name)
  return why and {"ds-beam." .. why, planet_name(name)} or {"ds-beam.reachable"}
end

local function fill_window(player, record)
  local frame = player.gui.screen[FRAME]
  if not frame then return end
  frame.clear()
  local entity = record.entity
  local bar = frame.add{type = "flow", direction = "horizontal"}
  bar.drag_target = frame
  bar.add{type = "label", caption = entity.localised_name, style = "frame_title", ignored_by_interaction = true}
  local grip = bar.add{type = "empty-widget", style = "draggable_space_header", ignored_by_interaction = true}
  grip.style.horizontally_stretchable = true
  grip.style.height = 24
  bar.add{type = "sprite-button", sprite = "utility/close", style = "frame_action_button", tags = {["ds-beam"] = "close"}}
  local body = frame.add{type = "frame", name = "body", direction = "vertical", style = "inside_shallow_frame_with_padding"}
  body.add{type = "label", name = "status", caption = status_text(record)}
  if not record.planet then return end
  body.add{type = "label", caption = {"ds-beam.choose"}, style = "caption_label"}
  local list = body.add{type = "table", name = "list", column_count = 3}
  list.style.horizontal_spacing = 16
  local function row(name, text, detail, where)
    list.add{type = "radiobutton", caption = text, state = record.target == name, tags = {["ds-beam"] = "target", target = name}}
    list.add{type = "label", caption = detail}
    list.add{type = "label", name = name and "where-" .. name or nil, caption = where}
  end
  row(nil, {"ds-beam.nowhere"}, "", "")
  for name in pairs(game.planets) do
    local range = name ~= record.planet and beams.range(record.planet, name)
    if range and entity.force.is_space_location_unlocked(name) then
      local full = beams.delivered(record.watts, range.gw * 1e9 * record.factor)
      row(name, planet_name(name), {"ds-beam.row", link.thousands(beams.distance(record.planet, name)), link.megawatts(record.watts), link.megawatts(full)},
        row_text(record, name))
    end
  end
end

-- Only texts change while a window is open, so that no button is replaced under the cursor.
local function update_window(player, record)
  local frame = player.gui.screen[FRAME]
  if not frame then return end
  frame.body.status.caption = status_text(record)
  if not frame.body.list then return end
  for name in pairs(game.planets) do
    local label = frame.body.list["where-" .. name]
    if label then label.caption = row_text(record, name) end
  end
end

local function close_window(player)
  storage.beams.open[player.index] = nil
  local frame = player.gui.screen[FRAME]
  if frame then frame.destroy() end
end

function beams.open_window(player, entity)
  local record = storage.beams.transmitters[entity.unit_number]
  if not record then return end
  close_window(player)
  local frame = player.gui.screen.add{type = "frame", name = FRAME, direction = "vertical"}
  frame.auto_center = true
  storage.beams.open[player.index] = entity.unit_number
  fill_window(player, record)
  player.opened = frame
end

local function refresh_windows()
  for index, unit in pairs(storage.beams.open) do
    local player, record = game.get_player(index), storage.beams.transmitters[unit]
    if player and record and record.entity.valid then update_window(player, record)
    elseif player then close_window(player)
    else storage.beams.open[index] = nil end
  end
end

------------------------------------------------------------------ events
function beams.on_built(entity)
  if relay.on_built(entity) then return true end
  local b = storage.beams
  local kind = spec.transmitters[entity.name]
  if not kind and entity.name ~= "ds-beam-receiver" then return false end
  local planet = entity.surface.planet
  local record = link.record(entity, planet and planet.name)
  if kind then
    record.watts, record.factor = kind.mw * 1e6, kind.factor
    -- A transmitter built over another one, as an upgrade, goes on with its target.
    for _, other in pairs(b.transmitters) do
      if (not other.entity.valid or other.entity == entity) and other.surface == record.surface and other.x == record.x and other.y == record.y then record.target = other.target end
    end
    b.transmitters[entity.unit_number] = record
  else
    b.receivers[entity.unit_number] = record
  end
  beams.rebuild()
  return true
end

function beams.on_removed(unit)
  relay.on_removed(unit)
  local b = storage.beams
  if b.transmitters[unit] or b.receivers[unit] then
    b.transmitters[unit], b.receivers[unit] = nil, nil
    beams.rebuild()
  end
end

beams.ticks =
{
  [shared.link_interval] = function(event)
    relay.transfer()
    beams.transfer()
    if event.tick % link.period_ticks == 0 then
      relay.rebuild()
      relay.show_states()
      beams.rebuild()
      show_states()
      refresh_windows()
    end
  end
}

local e = defines.events
beams.events =
{
  [e.on_space_platform_changed_state] = function()
    if next(storage.relay.relays) then relay.rebuild() beams.rebuild() end
  end,
  [e.on_entity_settings_pasted] = function(event)
    local from = storage.beams.transmitters[event.source.unit_number or 0]
    if from and event.destination.unit_number then beams.set_target(event.destination, from.target) end
  end,
  ["ds-open-beam"] = function(event)
    local player = game.get_player(event.player_index)
    local entity = player.selected
    if event.in_gui or not (entity and entity.valid and spec.transmitters[entity.name]) then return end
    if entity.force ~= player.force or not player.is_cursor_empty() then return end
    if player.controller_type ~= defines.controllers.remote and not player.can_reach_entity(entity) then return end
    beams.open_window(player, entity)
  end,
  [e.on_gui_closed] = function(event)
    if event.element and event.element.valid and event.element.name == FRAME then close_window(game.get_player(event.player_index)) end
  end,
  [e.on_gui_click] = function(event)
    local action = event.element and event.element.valid and event.element.tags["ds-beam"]
    if not action then return end
    local player = game.get_player(event.player_index)
    local record = storage.beams.transmitters[storage.beams.open[player.index] or 0]
    if action == "close" or not (record and record.entity.valid) then close_window(player) return end
    beams.set_target(record.entity, event.element.tags.target)
    fill_window(player, record)
  end
}

beams.remote =
{
  -- Target of a transmitter by the name of a planet, or nil for none. Returns whether it was accepted.
  set_beam_target = function(entity, target) return beams.set_target(entity, target) end,
  beam_state = function(entity)
    local record = storage.beams.transmitters[entity.unit_number]
    if record then return {target = record.target, obstacle = record.obstacle, sent = record.average, arrived = record.arrived_watts} end
  end,
  beam_distance = function(from, to) return beams.distance(from, to) end
}

return beams
