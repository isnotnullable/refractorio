local shared = require("shared")
local stops = require("scripts.stops")
local voltage = require("scripts.voltage")
local cooling = require("scripts.cooling")
local thermal = require("scripts.thermal")
local prospecting = require("scripts.prospecting")
local deposits = require("scripts.deposits")
local productivity = require("scripts.productivity")
local unlocks = require("scripts.unlocks")
local migration = require("scripts.migration")

local function init_storage()
  stops.init()
  voltage.init()
  cooling.init()
  thermal.init()
  prospecting.init()
  productivity.init()
  unlocks.update_all()
end

local function register(entity)
  local tracked = voltage.on_built(entity)
  tracked = cooling.on_built(entity) or tracked
  tracked = prospecting.on_built(entity) or tracked
  if tracked then script.register_on_object_destroyed(entity) end
end

local tracked_names, filters = {}, {}
for _, module in pairs({voltage, cooling, prospecting}) do
  for _, name in pairs(module.names()) do
    if not tracked_names[name] then
      tracked_names[name] = true
      filters[#filters + 1] = {filter = "name", name = name}
    end
  end
end

script.on_init(function()
  local running = game.tick > 0
  local former = running and migration.is_former_save()
  if former then
    migration.run()
  elseif running then
    -- An existing factory was not laid out for these rules, so they start switched off. This comes first,
    -- because registering a pole cuts its wires to other voltages while the rules are on.
    settings.global["ds-voltage-enabled"] = {value = false}
    settings.global["ds-space-temperature"] = {value = false}
  end
  init_storage()
  -- Added to a running game: pick up what already stands.
  local names = {}
  for name in pairs(tracked_names) do if prototypes.entity[name] then names[#names + 1] = name end end
  for _, surface in pairs(game.surfaces) do
    for _, entity in pairs(surface.find_entities_filtered{name = names}) do register(entity) end
  end
  if running then game.print({former and "ds-message.former-save" or "ds-message.existing-save"}) end
end)
script.on_configuration_changed(init_storage)

local function on_built(event)
  local entity = event.entity or event.destination
  if entity and entity.valid and tracked_names[entity.name] then register(entity) end
end
for _, name in pairs({"on_built_entity", "on_robot_built_entity", "on_space_platform_built_entity", "script_raised_built", "script_raised_revive", "on_entity_cloned"}) do
  script.on_event(defines.events[name], on_built, filters)
end

script.on_event(defines.events.on_object_destroyed, function(event)
  if event.type ~= defines.target_type.entity then return end
  voltage.on_removed(event.useful_id)
  cooling.on_removed(event.useful_id)
  prospecting.on_removed(event.useful_id)
  stops.forget(event.useful_id)
end)

script.on_nth_tick(shared.transformer_interval, voltage.transfer)
script.on_nth_tick(5, voltage.sweep)
script.on_nth_tick(10, function(event)
  cooling.on_tick_slice(event.tick)
  thermal.on_tick_slice(event.tick)
end)
script.on_nth_tick(60, function()
  voltage.check_transformers()
  prospecting.check_explorers()
  prospecting.place_deposits()
end)
script.on_nth_tick(120, prospecting.update_terminals)

script.on_event({defines.events.on_player_selected_area, defines.events.on_player_alt_selected_area}, prospecting.on_selected)
script.on_event(defines.events.on_sector_scanned, prospecting.on_sector_scanned)
script.on_event(defines.events.on_spider_command_completed, prospecting.on_arrived)
script.on_event("ds-toggle-explore", prospecting.on_hotkey)

script.on_event({defines.events.on_research_finished, defines.events.on_research_reversed}, function(event)
  productivity.on_research(event)
  unlocks.on_research(event)
end)
script.on_event({defines.events.on_technology_effects_reset, defines.events.on_force_reset}, productivity.on_reset)
script.on_event(defines.events.on_forces_merged, productivity.on_forces_merged)

script.on_event(defines.events.on_runtime_mod_setting_changed, function(event)
  if event.setting == "ds-voltage-enabled" and not settings.global[event.setting].value then voltage.release_all() end
  if event.setting == "ds-space-temperature" and not settings.global[event.setting].value then thermal.release_all() end
end)

-- Used by the test mod, and open to other mods that want the survey data.
remote.add_interface("refractorio",
{
  survey = function(surface_index, force_name)
    local s = prospecting.survey_of(game.surfaces[surface_index], game.forces[force_name])
    return {totals = s.totals, deposits = #s.deposits}
  end,
  platform_temperature = function(index) return storage.thermal[index] and storage.thermal[index].temperature end,
  survey_chunk = function(surface_index, force_name, cx, cy) prospecting.survey_deep(game.surfaces[surface_index], game.forces[force_name], cx, cy) end,
  deep_only = function(surface_index, force_name, cx, cy) deposits.on_surveyed(game.surfaces[surface_index], game.forces[force_name], cx, cy) end,
  deep_list = function() return deposits.list() end,
  toggle_exploring = function(spider) prospecting.toggle_explore(spider.force, spider) end
})
