-- The key, the button and the selection tool for overclocking. The rest is in scripts/overclock.lua.
local u = require("prototypes.util")
local shared = require("shared")

local types = table.deepcopy(shared.overclock_types)
types[#types + 1] = "entity-ghost"
local function selection(color, box)
  return {border_color = color, mode = {"any-entity", "same-force"}, cursor_box_type = box, entity_type_filters = types}
end
local on, off = selection({1.00, 0.72, 0.15}, "entity"), selection({0.55, 0.75, 1.00}, "not-allowed")
local icon = u.icons .. "overclock.png"
data:extend(
{
  {
    type = "selection-tool", name = "ds-overclock-tool", icon = icon, subgroup = "tool", order = "z[ds]-c", stack_size = 1, hidden = true,
    flags = {"not-stackable", "only-in-cursor", "spawnable"}, select = on, alt_select = off, reverse_select = off, skip_fog_of_war = false
  },
  {type = "custom-input", name = "ds-overclock", key_sequence = "CONTROL + SHIFT + O", action = "lua"},
  {type = "shortcut", name = "ds-overclock-tool", action = "spawn-item", item_to_spawn = "ds-overclock-tool", icon = icon, icon_size = 64, small_icon = icon, small_icon_size = 64, order = "z[ds]-b"},
  {type = "sprite", name = "ds-overclocked", filename = icon, size = 64, scale = 0.5, flags = {"icon"}}
})

-- These two refuse modules, beacons and the bonuses of a dimension, and still do.
local effects = {"speed", "consumption", "pollution"}
local own = {uses_module_effects = false, uses_beacon_effects = false, uses_surface_effects = false, uses_local_effects = true}
for _, machine in pairs({data.raw["assembling-machine"]["ds-cell-charger"], data.raw["assembling-machine"]["ds-particle-accelerator"], data.raw["mining-drill"]["burner-mining-drill"]}) do
  machine.allowed_effects, machine.effect_receiver = effects, table.deepcopy(own)
end
