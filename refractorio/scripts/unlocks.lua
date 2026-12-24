-- Copper refining opens with the science of the first other planet, whichever planet that is.
local unlocks = {}
local TECHNOLOGY = "ds-copper-refining"
local first_planets = {["metallurgic-science-pack"] = true, ["electromagnetic-science-pack"] = true, ["agricultural-science-pack"] = true}

function unlocks.update(force)
  local technology = force.technologies[TECHNOLOGY]
  if technology.enabled then return end
  for name in pairs(first_planets) do
    local planet = force.technologies[name]
    if planet and planet.researched then technology.enabled = true return end
  end
end

function unlocks.update_all() for _, force in pairs(game.forces) do unlocks.update(force) end end

function unlocks.on_research(event)
  if first_planets[event.research.name] then unlocks.update(event.research.force) end
end

return unlocks
