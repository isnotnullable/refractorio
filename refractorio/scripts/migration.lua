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

-- 0.2.2 had a switch for overclocking on every machine. Speed modules took its place, so those machines go back to normal.
function migration.drop_overclock_switch()
  local old = storage.overclock
  if not old then return end
  local count = 0
  for _, entry in pairs(old.machines.list) do
    local record = entry.data
    if record.icon and record.icon.valid then record.icon.destroy() end
    if record.entity.valid then record.entity.local_effect = {} count = count + 1 end
  end
  storage.overclock = nil
  for _, player in pairs(game.players) do
    local panel = player.gui.relative["ds-overclock-panel"]
    if panel then panel.destroy() end
  end
  if count > 0 then game.print({"ds-message.overclock-switch-gone", count}) end
end

-- Until 0.2.6 centrifuged ore left residue. A piece still in the machine is no product of its recipe any more and would block it.
function migration.clear_old_residue()
  for _, surface in pairs(game.surfaces) do
    for _, machine in pairs(surface.find_entities_filtered{name = "ds-ore-centrifuge"}) do
      local recipe, output = machine.get_recipe(), machine.get_output_inventory()
      local makes = false
      for _, product in pairs(recipe and recipe.products or {}) do if product.name == "ds-residue" then makes = true end end
      if recipe and not makes then
        for index = 1, #output do
          if output[index].valid_for_read and output[index].name == "ds-residue" then output[index].clear() end
        end
      end
    end
  end
end

return migration
