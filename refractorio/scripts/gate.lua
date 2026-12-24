-- The gate's place in the events of the game, and its functions for tests and other mods.
local gate = require("shared").gate
local core = require("scripts.gate-core")
local cargo = require("scripts.gate-cargo")
local gui = require("scripts.gate-gui")
local modifiers = require("scripts.gate-modifiers")
local dimensions = require("scripts.dimensions")
local e = defines.events

local function force_of(name) return game.forces[name] end

return
{
  init = core.init,
  names = function()
    local names = {"ds-gate", "ds-cargo-port"}
    for name in pairs(gate.feeders) do names[#names + 1] = name end
    return names
  end,
  on_built = function(entity) return core.on_built(entity) or cargo.on_built(entity) end,
  on_removed = function(unit) core.on_removed(unit) cargo.on_removed(unit) end,
  ticks =
  {
    [gate.interval] = function() core.charge() core.settle() end,
    [60] = function() cargo.tick() gui.refresh_all() end,
    [120] = function() core.link_feeders() cargo.link() end
  },
  events =
  {
    [e.on_gui_opened] = gui.on_opened,
    [e.on_gui_closed] = gui.on_closed,
    [e.on_gui_click] = gui.on_action,
    [e.on_gui_checked_state_changed] = gui.on_action,
    [e.on_gui_selection_state_changed] = gui.on_action,
    [e.on_pre_player_died] = core.on_death,
    [e.on_player_respawned] = core.on_respawn,
    [e.on_force_created] = core.on_force_created,
    [e.on_forces_merged] = core.on_forces_merged
  },
  -- Forces are given by name. Actions return true, or false and a localised reason.
  remote =
  {
    gate_state = function(force) return core.state(force_of(force)) end,
    gate_view = function(entity) return gui.view(entity) end,
    gate_set_bank = function(force, joules) core.state(force_of(force)).bank = joules end,
    gate_price = function(force) return core.price(force_of(force)) end,
    gate_time_to = function(force, joules) return core.time_to(core.state(force_of(force)), joules) end,
    gate_feeders_needed = function(force, joules, name) return core.feeders_needed(core.state(force_of(force)), joules, name) end,
    gate_odds = function(sway) return modifiers.odds(sway, true) end,
    gate_roll = function(sway) return modifiers.roll(sway, true) end,
    gate_choose = function(force, element) return core.choose(force_of(force), element) end,
    gate_sway = function(force, key) return core.toggle_sway(force_of(force), key) end,
    gate_use_igniter = function(force, wanted) return core.use_igniter(force_of(force), wanted) end,
    gate_open = function(force) return core.open(force_of(force)) end,
    gate_leave = function(traveller, force, element) return core.leave(traveller, force_of(force), element) end,
    gate_return = function(traveller, force) return core.come_home(traveller, force_of(force)) end,
    gate_repair = function(force) return core.repair(force_of(force)) end,
    gate_line = function(force) return core.line(force_of(force)) end,
    gate_port = function(entity, element, mode) return cargo.configure(entity, element, mode) end,
    gate_respawn_place = function(surface_index) return core.respawn_place(surface_index) end,
    -- A surface with the given modifiers that belongs to no gate, and its finish once the land is there.
    gate_make_surface = function(name, names, seed) return dimensions.create(name, names, seed) end,
    gate_furnish = function(surface, force, element, names) return dimensions.furnish(surface, force_of(force), element, names) end
  }
}
