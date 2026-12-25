-- The window with the periodic table, and what the accelerator finds.
local registry = require("scripts.registry")
local shared = require("shared")
local elements = require("elements")

local table_part = {}
local NAME, WINDOW, ACCELERATOR = "ds-element-table", "ds-element-window", "ds-particle-accelerator"
local PERIOD = 600

-- What else proves that a force has made an element, beside the item itself.
local proofs = {promethium = {"ds-promethium-147"}, plutonium = {"ds-plutonium-238"}, uranium = {"uranium-235", "ds-uranium-233"}, iron = {"molten-iron"}, copper = {"molten-copper"},
  -- Radium turns into radon by itself, and the statistics do not count that.
  radon = {"ds-radium"}, titanium = {}, lithium = {"lithium-plate"}, tungsten = {"tungsten-carbide"}, holmium = {"holmium-solution"},
  helium = {"ds-helium-barrel"}, nitrogen = {"ds-nitrogen-barrel"}, fluorine = {"fluorine-barrel"}}
local found_by = {}
for _, entry in ipairs(shared.discoveries) do found_by["ds-discover-" .. entry[1]] = entry[1] end

function table_part.init()
  storage.table = storage.table or {lit = {}, accelerators = registry.new()}
  -- A new version may have made recipes available again that a discovery had closed.
  for _, force in pairs(game.forces) do table_part.close_recipes(force) end
end

local function lit_of(force)
  local all = storage.table.lit
  all[force.index] = all[force.index] or {}
  return all[force.index]
end

function table_part.close_recipes(force)
  for name, key in pairs(found_by) do
    if force.technologies["ds-discovered-" .. key].researched and force.recipes[name].enabled then force.recipes[name].enabled = false end
  end
end

------------------------------------------------------------------ which tiles are lit
-- Looks only at elements that are still dark.
function table_part.update(force)
  local lit, items, fluids = lit_of(force), nil, nil
  for _, element in ipairs(elements) do
    if not lit[element.key] then
      if element.level == "name" then
        if force.technologies["ds-discovered-" .. element.key].researched then lit[element.key] = true end
      else
        if not items then
          items, fluids = {}, {}
          for _, surface in pairs(game.surfaces) do
            items[#items + 1] = force.get_item_production_statistics(surface).input_counts
            fluids[#fluids + 1] = force.get_fluid_production_statistics(surface).input_counts
          end
        end
        local names = {element.prototype}
        for _, name in pairs(proofs[element.key] or {}) do names[#names + 1] = name end
        for _, name in pairs(names) do
          for index = 1, #items do
            if (items[index][name] or 0) > 0 or (fluids[index][name] or 0) > 0 then lit[element.key] = true end
          end
        end
      end
    end
  end
  return lit
end

------------------------------------------------------------------ the window
local function tooltip(element, lit)
  local key = element.key
  local later = shared.beyond_elements[key] and not shared.beyond
  local kind = element.level == "full" and "full" or element.level == "by" and "by" or "name"
  return {"", {"ds-table.head", element.number, element.symbol, {"ds-element-name." .. key}}, "\n", {"ds-element-family." .. element.family}, "\n\n",
    {"ds-table.source", {"ds-element-source." .. key}}, "\n", {"ds-table.home", {"ds-element-home." .. key}}, "\n", {"ds-table.job", {"ds-element-job." .. key}}, "\n\n",
    {"ds-table.level-" .. kind}, "\n", {"ds-table." .. (lit and "lit" or later and "later" or "dark") .. ((kind == "name" and not later) and "-name" or "")}}
end

local function draw(window, force)
  local lit, count = table_part.update(force), 0
  local body = window.body
  body.clear()
  local places = {}
  for _, element in ipairs(elements) do places[element.row * 100 + element.column] = element end
  local grid = body.add{type = "table", name = "grid", column_count = 18, style = "filter_slot_table"}
  for row = 1, 9 do
    for column = 1, 18 do
      local element = places[row * 100 + column]
      if element then
        local on = lit[element.key]
        if on then count = count + 1 end
        local tile = grid.add{type = "button", name = element.key, caption = element.symbol, style = on and "green_slot" or "slot_button", tooltip = tooltip(element, on),
          tags = {["ds-table"] = element.key}}
        tile.style.font = "default-bold"
        tile.style.font_color = on and {1, 1, 1} or {0.55, 0.55, 0.55}
        tile.style.padding = 0
      else
        local gap = grid.add{type = "empty-widget"}
        gap.style.size = 40
      end
    end
  end
  body.add{type = "label", name = "count", caption = {"ds-table.count", count, #elements}}
end

function table_part.close(player)
  local window = player.gui.screen[WINDOW]
  if window then window.destroy() end
  player.set_shortcut_toggled(NAME, false)
end

function table_part.open(player)
  table_part.close(player)
  local window = player.gui.screen.add{type = "frame", name = WINDOW, direction = "vertical"}
  local bar = window.add{type = "flow", name = "bar", direction = "horizontal"}
  bar.drag_target = window
  bar.add{type = "label", caption = {"ds-table.title"}, style = "frame_title", ignored_by_interaction = true}
  local grip = bar.add{type = "empty-widget", style = "draggable_space_header", ignored_by_interaction = true}
  grip.style.horizontally_stretchable = true
  grip.style.height = 24
  bar.add{type = "sprite-button", name = "close", sprite = "utility/close", style = "frame_action_button", tags = {["ds-table"] = "close"}}
  window.add{type = "frame", name = "body", direction = "vertical", style = "inside_shallow_frame_with_padding"}
  draw(window, player.force)
  window.auto_center = true
  player.opened = window
  player.set_shortcut_toggled(NAME, true)
end

local function toggle(event)
  if event.prototype_name and event.prototype_name ~= NAME then return end
  local player = game.get_player(event.player_index)
  if player.gui.screen[WINDOW] then table_part.close(player) else table_part.open(player) end
end

local function on_click(event)
  local action = event.element and event.element.valid and event.element.tags["ds-table"]
  if not action then return end
  local player = game.get_player(event.player_index)
  if action == "close" then table_part.close(player) return end
  for _, element in ipairs(elements) do
    if element.key == action and element.prototype then
      local prototype = prototypes.item[element.prototype] or prototypes.fluid[element.prototype]
      if prototype and not prototype.hidden then player.open_factoriopedia_gui(prototype) end
    end
  end
end

------------------------------------------------------------------ the accelerator
local function discover(force, key, entity)
  local technology = force.technologies["ds-discovered-" .. key]
  if technology.researched then return end
  technology.researched = true
  lit_of(force)[key] = true
  table_part.close_recipes(force)
  local place = string.format("[gps=%d,%d,%s]", entity.position.x, entity.position.y, entity.surface.name)
  force.print({"ds-message.discovered", {"ds-element-name." .. key}, place})
end

function table_part.names() return {ACCELERATOR} end
function table_part.on_built(entity)
  if entity.name ~= ACCELERATOR then return false end
  registry.add(storage.table.accelerators, entity.unit_number, {entity = entity, done = entity.products_finished})
  return true
end
function table_part.on_removed(unit) registry.remove(storage.table.accelerators, unit) end

table_part.ticks =
{
  [60] = function()
    for _, entry in pairs(storage.table.accelerators.list) do
      local record = entry.data
      local entity = record.entity
      if entity.valid then
        local recipe = entity.get_recipe()
        if entity.products_finished > record.done then
          record.done = entity.products_finished
          -- A run lasts minutes, so the recipe seen a second ago is the one that has just finished.
          local key = record.recipe and found_by[record.recipe]
          if key then discover(entity.force, key, entity) end
        end
        record.recipe = recipe and recipe.name
      end
    end
  end,
  [PERIOD] = function()
    for _, force in pairs(game.forces) do if #force.players > 0 then table_part.update(force) end end
    for _, player in pairs(game.connected_players) do
      local window = player.gui.screen[WINDOW]
      if window then draw(window, player.force) end
    end
  end
}

local e = defines.events
table_part.events =
{
  [e.on_lua_shortcut] = toggle,
  [NAME] = function(event) toggle({player_index = event.player_index}) end,
  [e.on_gui_click] = on_click,
  [e.on_gui_closed] = function(event)
    if event.element and event.element.valid and event.element.name == WINDOW then table_part.close(game.get_player(event.player_index)) end
  end,
  [e.on_technology_effects_reset] = function(event) table_part.close_recipes(event.force) end,
  [e.on_forces_merged] = function(event)
    for key in pairs(storage.table.lit[event.source_index] or {}) do lit_of(event.destination)[key] = true end
    storage.table.lit[event.source_index] = nil
  end
}
table_part.remote = {elements_made = function(force_name) return table_part.update(game.forces[force_name]) end}

return table_part
