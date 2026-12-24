-- Stops or slows a machine for stated reasons and shows the latest one. A machine runs again when no reason is left,
-- and only machines stopped here are restarted here.
local stops = {}

function stops.init()
  storage.stops = storage.stops or {}
  -- Up to 0.1.1 a machine had one reason.
  for unit, current in pairs(storage.stops) do
    if current.reason then
      local reason = current.reason:find("^voltage") and "voltage" or current.reason
      storage.stops[unit] = {reasons = {[reason] = {variant = current.reason}}, shown = reason, icon = current.icon}
    end
  end
end

local function clear_marks(entity, current)
  if current.icon and current.icon.valid then current.icon.destroy() end
  current.icon = nil
  if entity and entity.valid then entity.custom_status = nil end
end

local function show(entity, current, reason)
  clear_marks(entity, current)
  local entry = current.reasons[reason]
  current.shown = reason
  if entry.label then entity.custom_status = {diode = defines.entity_status_diode.red, label = entry.label} end
  current.icon = rendering.draw_sprite
  {
    sprite = entry.sprite or "utility/warning_icon", target = entity, surface = entity.surface,
    x_scale = 0.5, y_scale = 0.5, render_layer = "entity-info-icon"
  }
end

local function apply(entity, current)
  local halted = false
  for _, entry in pairs(current.reasons) do if not entry.run then halted = true end end
  if entity.disabled_by_script ~= halted then entity.disabled_by_script = halted end
end

-- `variant` tells two forms of one reason apart, such as two wrong voltages.
function stops.stop(entity, reason, label, sprite, variant, run)
  local unit = entity.unit_number
  local current = storage.stops[unit]
  if not current then current = {reasons = {}} storage.stops[unit] = current end
  local entry = current.reasons[reason]
  if not entry or entry.variant ~= variant then
    current.reasons[reason] = {label = label, sprite = sprite, variant = variant, run = run}
    show(entity, current, reason)
  else
    entry.run = run
  end
  apply(entity, current)
end

-- Slowed machines run part of the time. Call this once per period; `run` says whether this is a running period.
function stops.slow(entity, reason, run, label, sprite) stops.stop(entity, reason, label, sprite, nil, run) end

-- Drop the reasons given, or all of them.
function stops.resume(entity, ...)
  local unit = entity.unit_number
  local current = storage.stops[unit]
  if not current then return end
  if select("#", ...) == 0 then current.reasons = {}
  else for _, reason in pairs({...}) do current.reasons[reason] = nil end end
  local left = next(current.reasons)
  if not left then
    storage.stops[unit] = nil
    clear_marks(entity, current)
    entity.disabled_by_script = false
    return
  end
  if not current.reasons[current.shown] then show(entity, current, left) end
  apply(entity, current)
end

function stops.is_stopped(entity, reason)
  local current = storage.stops[entity.unit_number]
  return current ~= nil and (reason == nil or current.reasons[reason] ~= nil)
end

function stops.forget(unit)
  local current = storage.stops[unit]
  if current and current.icon and current.icon.valid then current.icon.destroy() end
  storage.stops[unit] = nil
end

return stops
