-- Stops or slows a machine for a stated reason and shows why. Only machines stopped here are restarted here.
local stops = {}

function stops.init() storage.stops = storage.stops or {} end

function stops.stop(entity, reason, label, sprite)
  local unit = entity.unit_number
  local current = storage.stops[unit]
  if current and current.reason == reason then return end
  if current then stops.clear_marks(entity, current) end
  entity.disabled_by_script = true
  entity.custom_status = {diode = defines.entity_status_diode.red, label = label}
  local icon = rendering.draw_sprite
  {
    sprite = sprite, target = entity, surface = entity.surface,
    x_scale = 0.5, y_scale = 0.5, render_layer = "entity-info-icon"
  }
  storage.stops[unit] = {reason = reason, icon = icon}
end

-- Slowed machines run part of the time. Call this once per period; `run` says whether this is a running period.
function stops.slow(entity, reason, run, label, sprite)
  stops.stop(entity, reason, label, sprite)
  if entity.disabled_by_script == run then entity.disabled_by_script = not run end
end

function stops.clear_marks(entity, current)
  if current.icon and current.icon.valid then current.icon.destroy() end
  if entity.valid then entity.custom_status = nil end
end

function stops.resume(entity)
  local current = storage.stops[entity.unit_number]
  if not current then return end
  storage.stops[entity.unit_number] = nil
  stops.clear_marks(entity, current)
  entity.disabled_by_script = false
end

function stops.is_stopped(entity) return storage.stops[entity.unit_number] ~= nil end

function stops.forget(unit)
  local current = storage.stops[unit]
  if current and current.icon and current.icon.valid then current.icon.destroy() end
  storage.stops[unit] = nil
end

return stops
