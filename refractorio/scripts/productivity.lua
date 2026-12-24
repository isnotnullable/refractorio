-- Endless mining productivity research with shrinking gains.
-- The engine gives every level of an endless technology the same bonus, so this script sets the bonus instead.
local shared = require("shared")
local productivity = {}
local first, name = shared.mining_first_scripted_level, "mining-productivity-3"

local function scripted_bonus(level)
  local total = 0
  for step = first, level do total = total + shared.mining_gain(step) end
  return total
end

-- Only the difference is added, so bonuses from other mods stay in place.
local function apply(force)
  local technology = force.technologies[name]
  if not technology then return end
  local target = scripted_bonus(technology.researched and technology.level or technology.level - 1)
  local current = storage.mining_bonus[force.index] or 0
  if target == current then return end
  force.mining_drill_productivity_bonus = math.max(0, force.mining_drill_productivity_bonus + target - current)
  storage.mining_bonus[force.index] = target
end

function productivity.init()
  if storage.mining_bonus then return end
  storage.mining_bonus = {}
  -- Clears the vanilla bonus of levels researched before this script existed. Each reset runs on_reset below.
  for _, force in pairs(game.forces) do force.reset_technology_effects() end
end

function productivity.on_research(event)
  local technology = event.research
  if technology.name ~= name then return end
  apply(technology.force)
  if event.name == defines.events.on_research_finished and not event.by_script then
    technology.force.print({"ds-message.mining-productivity", string.format("%.1f", technology.force.mining_drill_productivity_bonus * 100)})
  end
end

-- The game has just recalculated every bonus from the technologies alone.
function productivity.on_reset(event)
  if not storage.mining_bonus then return end
  storage.mining_bonus[event.force.index] = 0
  apply(event.force)
end

function productivity.on_forces_merged(event)
  storage.mining_bonus[event.source_index] = nil
  apply(event.destination)
end

return productivity
