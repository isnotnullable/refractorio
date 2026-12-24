-- Ores that a new version adds to a planet appear on planets that already exist, in land not yet explored.
local worlds = {}

function worlds.add_new_ores()
  for name, planet in pairs(game.planets) do
    local surface = planet.surface
    local wanted = surface and planet.prototype.map_gen_settings
    if wanted then
      local current, changed = surface.map_gen_settings, false
      for control in pairs(wanted.autoplace_controls or {}) do
        if control:sub(1, 3) == "ds-" and not current.autoplace_controls[control] then
          current.autoplace_controls[control] = {frequency = 1, size = 1, richness = 1}
          changed = true
        end
      end
      local entities = current.autoplace_settings.entity
      for entity in pairs(wanted.autoplace_settings.entity and wanted.autoplace_settings.entity.settings or {}) do
        if entity:sub(1, 3) == "ds-" and entities and not entities.settings[entity] then
          entities.settings[entity] = {frequency = 1, size = 1, richness = 1}
          changed = true
        end
      end
      if changed then surface.map_gen_settings = current end
    end
  end
end

return worlds
