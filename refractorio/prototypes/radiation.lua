-- Radiation: a damage type, what armour does against it, and a chest that keeps it in.
local u = require("prototypes.util")
local shared = require("shared")
local I = u.I

data:extend({{type = "damage-type", name = "ds-radiation"}})
for name, share in pairs(shared.radiation.armour) do
  local armour = data.raw.armor[name]
  if armour then
    armour.resistances = armour.resistances or {}
    table.insert(armour.resistances, {type = "ds-radiation", percent = share * 100})
  end
end

local lead = {0.62, 0.64, 0.74}
local chest = u.copy_entity("container", "steel-chest", "ds-lead-chest", lead, {"picture"})
data:extend({chest, u.copy_item("steel-chest", "ds-lead-chest", lead, {order = "a[items]-d[lead]"})})
u.building("ds-lead-chest", 1, {I("steel-chest", 1), I("ds-lead-plate", 20)})
u.unlock("uranium-processing", "ds-lead-chest")

for name, level in pairs(shared.radiation.items) do
  local item = data.raw.item[name] or data.raw.capsule[name]
  item.custom_tooltip_fields = item.custom_tooltip_fields or {}
  table.insert(item.custom_tooltip_fields, {name = {"ds-tooltip.radiation"}, value = {"ds-tooltip.radiation-" .. level}})
end
