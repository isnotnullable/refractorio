-- The particle accelerator and the button of the periodic table.
local u = require("prototypes.util")
local shared = require("shared")
local I, F = u.I, u.F

data:extend({{type = "recipe-category", name = "ds-acceleration"}, {type = "item-subgroup", name = "ds-discoveries", group = "ds-elements", order = "99"}})
local tint = {0.70, 1.00, 0.92}
u.machine("electromagnetic-plant", "ds-particle-accelerator", tint, "ds-acceleration", shared.accelerator_mw .. "MW", "h",
{
  module_slots = 0, allowed_effects = {}, effect_receiver = {uses_module_effects = false, uses_beacon_effects = false, uses_surface_effects = false},
  energy_source = {type = "electric", usage_priority = "secondary-input", drain = "0W", emissions_per_minute = {}}
})
u.building("ds-particle-accelerator", 60, {I("superconductor", 200), I("supercapacitor", 50), I("processing-unit", 100), I("ds-titanium", 100), I("ds-lead-plate", 200), I("concrete", 500)})

local symbols = {}
for _, element in pairs(require("elements")) do symbols[element.key] = element end
local recipes = {"ds-particle-accelerator"}
for index, entry in ipairs(shared.discoveries) do
  local key, target, beam = entry[1], entry[2], entry[3]
  local name, icon = "ds-discover-" .. key, u.icons .. "discovery-" .. key .. ".png"
  u.recipe(name, {"ds-acceleration"}, entry[4], {I(target[1], target[2]), data.raw.fluid[beam[1]] and F(beam[1], beam[2]) or I(beam[1], beam[2])}, {},
    {icon = icon, subgroup = "ds-discoveries", order = string.format("%03d", symbols[key].number), allow_productivity = false, allow_quality = false,
     localised_name = {"recipe-name.ds-discover", {"ds-element-name." .. key}}})
  recipes[#recipes + 1] = name
  data:extend(
  {
    {
      -- Researched by scripts/table.lua when an accelerator finishes. The gate asks for it.
      type = "technology", name = "ds-discovered-" .. key, icon = icon, hidden = true, effects = {},
      research_trigger = {type = "scripted", icon = icon, trigger_description = {"recipe-name.ds-discover", {"ds-element-name." .. key}}},
      localised_name = {"ds-element-name." .. key}, localised_description = {"technology-description.ds-discovered"}
    }
  })
end
u.tech("ds-particle-accelerator", "ds-particle-accelerator", nil, 2000, 60, "alcspumeg", {"ds-ultra-high-voltage", "ds-isotopes", "production-science-pack", "utility-science-pack"}, recipes)

data:extend(
{
  {type = "custom-input", name = "ds-element-table", key_sequence = "CONTROL + SHIFT + T", action = "lua"},
  {type = "shortcut", name = "ds-element-table", action = "lua", associated_control_input = "ds-element-table", icon = u.icons .. "elements-tab.png", icon_size = 64,
   small_icon = u.icons .. "elements-tab.png", small_icon_size = 64, order = "z[ds]", toggleable = true}
})
