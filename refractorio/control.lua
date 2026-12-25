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
local worlds = require("scripts.worlds")
local hub = require("scripts.hub")

local function init_storage()
  stops.init()
  voltage.init()
  cooling.init()
  thermal.init()
  prospecting.init()
  productivity.init()
  unlocks.update_all()
  for _, part in pairs(hub.parts) do if part.init then part.init() end end
end

local function register(entity)
  local tracked = voltage.on_built(entity)
  tracked = cooling.on_built(entity) or tracked
  tracked = prospecting.on_built(entity) or tracked
  for _, part in pairs(hub.parts) do if part.on_built then tracked = part.on_built(entity) or tracked end end
  if tracked then script.register_on_object_destroyed(entity) end
end

local tracked_names, filters = {}, {}
local trackers = {voltage, cooling, prospecting}
for _, part in pairs(hub.parts) do if part.names then trackers[#trackers + 1] = part end end
for _, module in pairs(trackers) do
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
    settings.global["ds-radiation"] = {value = false}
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
script.on_configuration_changed(function(change)
  init_storage()
  migration.drop_overclock_switch()
  migration.clear_old_residue()
  worlds.add_new_ores()
  -- Recipes added to a technology that is already researched.
  if change.mod_changes["refractorio"] then
    for _, force in pairs(game.forces) do force.reset_technology_effects() end
  end
end)

local function on_built(event)
  local entity = event.entity or event.destination
  if entity and entity.valid and tracked_names[entity.name] then register(entity) end
end
for _, name in pairs({"on_built_entity", "on_robot_built_entity", "on_space_platform_built_entity", "script_raised_built", "script_raised_revive", "on_entity_cloned"}) do
  script.on_event(defines.events[name], on_built, filters)
end

local ticks = hub.join("ticks",
{
  [shared.transformer_interval] = voltage.transfer,
  [5] = voltage.sweep,
  [10] = function(event)
    cooling.on_tick_slice(event.tick)
    thermal.on_tick_slice(event.tick)
  end,
  [60] = function()
    voltage.check_transformers()
    prospecting.check_explorers()
    prospecting.place_deposits()
  end,
  [120] = prospecting.update_terminals
})
for interval, handler in pairs(ticks) do script.on_nth_tick(interval, handler) end

local e = defines.events
local function on_research(event)
  productivity.on_research(event)
  unlocks.on_research(event)
end
local events = hub.join("events",
{
  [e.on_object_destroyed] = function(event)
    if event.type ~= defines.target_type.entity then return end
    local unit = event.useful_id
    voltage.on_removed(unit)
    cooling.on_removed(unit)
    prospecting.on_removed(unit)
    for _, part in pairs(hub.parts) do if part.on_removed then part.on_removed(unit) end end
    stops.forget(unit)
  end,
  [e.on_player_selected_area] = prospecting.on_selected,
  [e.on_player_alt_selected_area] = prospecting.on_selected,
  [e.on_sector_scanned] = prospecting.on_sector_scanned,
  [e.on_spider_command_completed] = prospecting.on_arrived,
  [e.on_research_finished] = on_research,
  [e.on_research_reversed] = on_research,
  [e.on_technology_effects_reset] = productivity.on_reset,
  [e.on_force_reset] = productivity.on_reset,
  [e.on_forces_merged] = productivity.on_forces_merged,
  [e.on_runtime_mod_setting_changed] = function(event)
    if event.setting == "ds-voltage-enabled" and not settings.global[event.setting].value then voltage.release_all() end
    if event.setting == "ds-space-temperature" and not settings.global[event.setting].value then thermal.release_all() end
  end,
  ["ds-toggle-explore"] = prospecting.on_hotkey
})
for id, handler in pairs(events) do script.on_event(id, handler) end

-- Used by the test mod, and open to other mods that want the survey data.
remote.add_interface("refractorio", hub.join("remote",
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
}))
