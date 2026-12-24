-- Joins the 0.2 parts to the events of the game. A part is a table with any of these fields:
--   init()               at the start of a game and after every update of the mods
--   names()              names of the entities it wants to hear about
--   on_built(entity, e)  returns true when it keeps a record of the entity; e is the event, or nil
--   on_removed(unit)     an entity it may have kept is gone
--   events = {[id] = f}  ticks = {[n] = f}  remote = {name = f}
local hub = {}

hub.parts = {}
for _, name in pairs({"byproducts", "equipment", "beams", "shattered", "gate", "table", "overclock"}) do hub.parts[#hub.parts + 1] = require("scripts." .. name) end

local function chain(old, new)
  if not old then return new end
  return function(event) old(event) new(event) end
end

-- Handlers of 0.1 and of every part, joined into one for each event.
function hub.join(field, base)
  for _, part in pairs(hub.parts) do
    for key, handler in pairs(part[field] or {}) do base[key] = chain(base[key], handler) end
  end
  return base
end

return hub
