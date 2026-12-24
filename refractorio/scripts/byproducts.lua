-- The radon tracer: the only way to find deep uranium.
local shared = require("shared")
local deposits = require("scripts.deposits")
local prospecting = require("scripts.prospecting")
local part = {}

local function on_effect(event)
  if event.effect_id ~= "ds-radon-tracer" then return end
  local user = event.source_entity
  if not (user and user.valid) then return end
  local surface = game.surfaces[event.surface_index]
  local found = deposits.trace(surface, user.force, user.position, shared.tracer_reach)
  local notify = user.type == "character" and user.player or user.force
  if not found then notify.print({"ds-message.trace-elsewhere"})
  elseif found == 0 then notify.print({"ds-message.trace-empty", shared.tracer_reach})
  else notify.print({"ds-message.trace-found", found}) end
end

part.events = {[defines.events.on_script_trigger_effect] = on_effect}

-- Used by the test mod.
part.remote =
{
  sample = function(kit, surface_index, origin, area) return prospecting.sample(kit, origin, game.surfaces[surface_index].find_entities_filtered{type = "resource", area = area}) end,
  -- Where deep deposits are, whether anybody has found them or not.
  deep_cells = function(surface_index, from, to) return deposits.peek(game.surfaces[surface_index], from, to) end
}

return part
