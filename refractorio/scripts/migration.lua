-- A save made with Deep Systems 0.1.0, the mod's former name. Its buildings keep their names, but its records are gone.
local migration = {}
local kinds = {"assembling-machine", "furnace", "mining-drill", "lab", "beacon", "radar", "rocket-silo", "inserter", "asteroid-collector"}

function migration.is_former_save()
  if game.surfaces["ds-grid"] then return true end
  for _, force in pairs(game.forces) do
    if force.technologies["ds-ore-crushing"].researched then return true end
  end
  for _, surface in pairs(game.surfaces) do
    if surface.count_entities_filtered{name = {"ds-jaw-crusher", "ds-refrigerated-chest", "ds-prospector-radar", "ds-magnetite", "ds-chalcopyrite"}, limit = 1} > 0 then return true end
  end
  return false
end

-- Runs before anything is registered.
function migration.run()
  for _, surface in pairs(game.surfaces) do
    -- The old mod stopped machines and can no longer restart them.
    for _, machine in pairs(surface.find_entities_filtered{type = kinds}) do
      if machine.disabled_by_script then
        machine.disabled_by_script = false
        machine.custom_status = nil
      end
    end
    -- Big poles used to carry high voltage. Towers take their place, wires included, so no grid falls apart.
    if not surface.platform and surface.name ~= "ds-grid" then
      for _, pole in pairs(surface.find_entities_filtered{name = "big-electric-pole"}) do
        surface.create_entity{name = "ds-high-voltage-tower", position = pole.position, force = pole.force, quality = pole.quality, fast_replace = true, spill = false}
      end
    end
  end
  local grid = game.surfaces["ds-grid"]
  if grid then for _, part in pairs(grid.find_entities()) do part.destroy() end end
end

return migration
