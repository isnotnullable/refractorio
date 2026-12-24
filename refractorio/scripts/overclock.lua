-- Overclocking: any machine can be set to twice its speed for four times its power. It is free and needs no technology.
-- The game adds a machine's own effect to those of its modules and beacons. So that the result is really twice and four
-- times what the machine would do otherwise, the effect is worked out from them, and again when they change.
local shared = require("shared")
local registry = require("scripts.registry")

local overclock = {}
local e = defines.events
local TAG, PANEL, CHECK, TOOL = "ds-overclock", "ds-overclock-panel", "ds-overclock-check", "ds-overclock-tool"
local windows =
{
  ["assembling-machine"] = "assembling_machine_gui", furnace = "furnace_gui", lab = "lab_gui", ["mining-drill"] = "mining_drill_gui", ["rocket-silo"] = "rocket_silo_gui"
}

-- machines: registry of {entity, icon, place, speed, consumption}, the last two being the bonuses it should show
-- places["surface:x:y"] = unit, to find a machine again when an upgrade takes its place
function overclock.init() storage.overclock = storage.overclock or {machines = registry.new(), places = {}} end

------------------------------------------------------------------ which machines
local able = {}
local function check(prototype)
  if prototype.hidden or not windows[prototype.type] then return false end
  local receiver, allowed = prototype.effect_receiver, prototype.allowed_effects
  return receiver ~= nil and receiver.uses_local_effects and allowed ~= nil and allowed.speed and allowed.consumption or false
end
function overclock.can(prototype)
  local known = able[prototype.name]
  if known == nil then known = check(prototype) able[prototype.name] = known end
  return known
end

function overclock.names()
  local filters, names = {}, {}
  for _, kind in pairs(shared.overclock_types) do filters[#filters + 1] = {filter = "type", type = kind} end
  for name, prototype in pairs(prototypes.get_entity_filtered(filters)) do
    if overclock.can(prototype) then names[#names + 1] = name end
  end
  return names
end

------------------------------------------------------------------ switching
local function place_of(entity) return entity.surface_index .. ":" .. entity.position.x .. ":" .. entity.position.y end

local function forget(unit)
  local st = storage.overclock
  local record = registry.remove(st.machines, unit)
  if not record then return end
  if record.icon and record.icon.valid then record.icon.destroy() end
  if st.places[record.place] == unit then st.places[record.place] = nil end
end

-- What modules, beacons and the surface do to a machine is read with a large effect of its own on top, because the game
-- hides how far they go below its floor.
local PROBE = 100
local function tune(record)
  local entity, rule = record.entity, shared.overclock
  entity.local_effect = {speed = PROBE, consumption = PROBE}
  local all = entity.effects or {}
  local speed, consumption = (all.speed or 0) - PROBE, (all.consumption or 0) - PROBE
  record.speed = rule.speed * math.max(rule.floor, 1 + speed) - 1
  record.consumption = rule.power * math.max(rule.floor, 1 + consumption) - 1
  entity.local_effect = {speed = record.speed - speed, consumption = record.consumption - consumption}
end

local function look(unit, record)
  local entity = record.entity
  if not entity.valid then forget(unit) return end
  if math.abs(entity.speed_bonus - record.speed) > 0.001 or math.abs(entity.consumption_bonus - record.consumption) > 0.001 then tune(record) end
end

local function follow()
  local set, rule = storage.overclock.machines, shared.overclock
  if #set.list > 0 then registry.walk(set, math.min(rule.most, math.ceil(#set.list / rule.rounds)), look) end
end

local function is_ghost(entity) return entity.type == "entity-ghost" end
local function prototype_of(entity)
  if not is_ghost(entity) then return entity.prototype end
  return entity.ghost_prototype
end

function overclock.is_on(entity)
  if is_ghost(entity) then return entity.tags ~= nil and entity.tags[TAG] == true end
  return entity.unit_number ~= nil and registry.get(storage.overclock.machines, entity.unit_number) ~= nil
end

function overclock.set_tag(ghost, on)
  local tags = ghost.tags or {}
  tags[TAG] = on or nil
  ghost.tags = tags
end

local function refresh_panels(entity)
  for _, player in pairs(entity.force.connected_players) do
    if player.opened_gui_type == defines.gui_type.entity and player.opened == entity then
      local panel = player.gui.relative[PANEL]
      if panel then panel[CHECK].state = overclock.is_on(entity) end
    end
  end
end

-- Returns true when something changed.
function overclock.set(entity, on)
  if not overclock.can(prototype_of(entity)) or overclock.is_on(entity) == on then return false end
  if is_ghost(entity) then overclock.set_tag(entity, on) return true end
  if on then
    local st, unit, place = storage.overclock, entity.unit_number, place_of(entity)
    st.places[place] = unit
    local record =
    {
      entity = entity, place = place,
      icon = rendering.draw_sprite
      {
        sprite = "ds-overclocked", target = {entity = entity, offset = {entity.prototype.selection_box.right_bottom.x - 0.35, entity.prototype.selection_box.left_top.y + 0.35}},
        surface = entity.surface, forces = {entity.force}, only_in_alt_mode = true, x_scale = 0.8, y_scale = 0.8, render_layer = "entity-info-icon-above"
      }
    }
    registry.add(st.machines, unit, record)
    tune(record)
    script.register_on_object_destroyed(entity)
  else
    entity.local_effect = {}
    forget(entity.unit_number)
  end
  refresh_panels(entity)
  return true
end

------------------------------------------------------------------ building, copying, dying
-- A machine is set again after an upgrade in place, from the tags of a blueprint or a ghost, and as the copy of another.
function overclock.on_built(entity, event)
  if not overclock.can(entity.prototype) then return end
  local st = storage.overclock
  local place = place_of(entity)
  local before = st.places[place]
  if before and before ~= entity.unit_number then
    local record = registry.get(st.machines, before)
    -- The old machine is gone or on its way out. One that a script has carried elsewhere keeps its own setting.
    local replaced = record and not (record.entity.valid and place_of(record.entity) ~= place)
    if replaced then forget(before) overclock.set(entity, true) else st.places[place] = nil end
  end
  if not event then
    -- Standing since before the mod was added. If the mod was here once and taken out, the game has kept the effect.
    local effect = entity.local_effect
    if effect and (effect.speed or 0) > 0 and (effect.consumption or 0) > 0 then overclock.set(entity, true) end
  end
  local source = event and event.source
  if event and event.tags and event.tags[TAG] or source and source.valid and overclock.is_on(source) then overclock.set(entity, true) end
end

function overclock.on_removed(unit) forget(unit) end

local function on_died(event)
  if event.ghost and event.unit_number and registry.get(storage.overclock.machines, event.unit_number) then overclock.set_tag(event.ghost, true) end
end

local function on_copied(event)
  local from, to = event.source, event.destination
  if from.valid and to.valid and overclock.can(prototype_of(from)) then overclock.set(to, overclock.is_on(from)) end
end

-- A blueprint placed over machines that already stand. The game itself looks after the tags of ghosts.
local function on_blueprint_over(event)
  if is_ghost(event.entity) then return end
  overclock.set(event.entity, event.tags ~= nil and event.tags[TAG] == true)
end

-- blueprint: item or record; mapping: its entity numbers and the machines they stand for
function overclock.tag_blueprint(blueprint, mapping)
  for index, entity in pairs(mapping) do
    if entity.valid and overclock.can(prototype_of(entity)) and overclock.is_on(entity) then blueprint.set_blueprint_entity_tag(index, TAG, true) end
  end
end

-- Whether this item or record holds the blueprint that the mapping describes
local function matches(blueprint, mapping)
  if not (blueprint and blueprint.valid) then return false end
  if blueprint.object_name == "LuaRecord" then
    if blueprint.type ~= "blueprint" then return false end
  elseif not (blueprint.valid_for_read and blueprint.is_blueprint) then return false end
  local entities = blueprint.get_blueprint_entities() or {}
  for index, entity in pairs(mapping) do
    local name = entity.valid and (is_ghost(entity) and entity.ghost_name or entity.name)
    if name and not (entities[index] and entities[index].name == name) then return false end
  end
  return true
end

local function on_blueprint(event)
  local player = game.get_player(event.player_index)
  local mapping, any = event.mapping.get(), false
  for _, entity in pairs(mapping) do any = any or entity.valid and overclock.can(prototype_of(entity)) and overclock.is_on(entity) end
  if not any then return end
  -- Where the new blueprint is depends on whether it was made with the tool, copied or changed.
  for _, blueprint in ipairs({event.record or false, event.stack or false, player.blueprint_to_setup or false, player.cursor_stack or false}) do
    if matches(blueprint, mapping) then overclock.tag_blueprint(blueprint, mapping) return end
  end
end

local function on_moved(event)
  local entity = event.entity
  local record = entity.valid and entity.unit_number and registry.get(storage.overclock.machines, entity.unit_number)
  if not record then return end
  local places = storage.overclock.places
  if places[record.place] == entity.unit_number then places[record.place] = nil end
  record.place = place_of(entity)
  places[record.place] = entity.unit_number
end

-- An icon whose force is gone would be shown to everyone.
local function on_merged()
  for _, entry in pairs(storage.overclock.machines.list) do
    local record = entry.data
    if record.entity.valid and record.icon.valid then record.icon.forces = {record.entity.force} end
  end
end

------------------------------------------------------------------ what the player sees
local units = {{1e9, "GW"}, {1e6, "MW"}, {0, "kW"}}
function overclock.watts(value)
  for _, unit in ipairs(units) do
    if value >= unit[1] then return string.format("%.4g ", value / (unit[1] == 0 and 1e3 or unit[1])) .. unit[2] end
  end
end

-- The most a machine may draw, in watts
local function draw_of(entity)
  local bonus = is_ghost(entity) and (overclock.is_on(entity) and shared.overclock.power - 1 or 0) or entity.consumption_bonus or 0
  return prototype_of(entity).get_max_energy_usage(entity.quality) * 60 * (1 + bonus)
end

-- Switches all of them and says how many changed and what that does to the power they may draw.
function overclock.set_many(entities, force, on)
  local count, watts = 0, 0
  for _, entity in pairs(entities) do
    if entity.valid and entity.force == force and overclock.can(prototype_of(entity)) then
      local before = draw_of(entity)
      if overclock.set(entity, on) then count, watts = count + 1, watts + math.abs(draw_of(entity) - before) end
    end
  end
  if count == 0 then return count, {"ds-overclock.none"} end
  return count, {on and "ds-overclock.on" or "ds-overclock.off", count, overclock.watts(watts)}
end

local function tell(player, text) player.create_local_flying_text{text = text, create_at_cursor = true} end

local function on_key(event)
  local player = game.get_player(event.player_index)
  local entity = player.selected
  if not entity or not (windows[entity.type] or is_ghost(entity)) then return end
  if entity.force ~= player.force or not overclock.can(prototype_of(entity)) then tell(player, {"ds-overclock.cannot"}) return end
  local _, text = overclock.set_many({entity}, player.force, not overclock.is_on(entity))
  tell(player, text)
end

local function on_area(on)
  return function(event)
    if event.item ~= TOOL then return end
    local player = game.get_player(event.player_index)
    local _, text = overclock.set_many(event.entities, player.force, on)
    tell(player, text)
  end
end

local function on_opened(event)
  local player = game.get_player(event.player_index)
  local old = player.gui.relative[PANEL]
  if old then old.destroy() end
  local entity = event.entity
  if not (entity and entity.valid and windows[entity.type] and overclock.can(entity.prototype)) then return end
  local panel = player.gui.relative.add
  {
    type = "frame", name = PANEL, direction = "vertical",
    anchor = {gui = defines.relative_gui_type[windows[entity.type]], position = defines.relative_gui_position.right, name = entity.name}
  }
  panel.add{type = "checkbox", name = CHECK, state = overclock.is_on(entity), caption = {"ds-overclock.check"}, tooltip = {"ds-overclock.explained"}}
end

local function on_checked(event)
  if event.element.name ~= CHECK then return end
  local player = game.get_player(event.player_index)
  local entity = player.opened_gui_type == defines.gui_type.entity and player.opened
  if entity and entity.valid and entity.force == player.force then
    local _, text = overclock.set_many({entity}, player.force, event.element.state)
    tell(player, text)
  end
  if entity and entity.valid then event.element.state = overclock.is_on(entity) end
end

overclock.events =
{
  [TAG] = on_key,
  [e.on_player_selected_area] = on_area(true),
  [e.on_player_alt_selected_area] = on_area(false),
  [e.on_player_reverse_selected_area] = on_area(false),
  [e.on_post_entity_died] = on_died,
  [e.on_entity_settings_pasted] = on_copied,
  [e.on_blueprint_settings_pasted] = on_blueprint_over,
  [e.on_player_setup_blueprint] = on_blueprint,
  [e.script_raised_teleported] = on_moved,
  [e.on_forces_merged] = on_merged,
  [e.on_gui_opened] = on_opened,
  [e.on_gui_checked_state_changed] = on_checked
}

overclock.ticks = {[shared.overclock.interval] = follow}

overclock.remote =
{
  can_overclock = function(name) return prototypes.entity[name] ~= nil and overclock.can(prototypes.entity[name]) end,
  overclocked = function(entity) return overclock.is_on(entity) end,
  set_overclock = function(entity, on) return overclock.set(entity, on == true) end
}

return overclock
