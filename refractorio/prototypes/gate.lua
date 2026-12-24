-- The gate, its feeders, the return gate, the cargo port, and what can be built into the gate.
local u = require("prototypes.util")
local gate = require("shared").gate
local I = u.I

------------------------------------------------------------------ no sky in a dimension
-- Dimensions set this property to 0. Everything that reaches for the sky needs 1, which every other place has.
data:extend({{type = "surface-property", name = "ds-sky", default_value = 1}})
local function needs_sky(entity)
  entity.surface_conditions = entity.surface_conditions or {}
  table.insert(entity.surface_conditions, {property = "ds-sky", min = 1})
end
-- Rocket silos and landing pads follow in gate-late.lua, so that those of other mods are among them.
for _, name in pairs({"ds-relay-ground-station", "ds-relay-receiver", "ds-beam-transmitter", "ds-caesium-beam-transmitter", "ds-niobium-beam-transmitter", "ds-beam-receiver"}) do
  local entity = data.raw["electric-energy-interface"][name]
  needs_sky(entity)
end

------------------------------------------------------------------ buildings
-- Only the shattered planet has this pressure and gravity.
local function shattered_only() return {{property = "pressure", min = 20, max = 20}, {property = "gravity", min = 2, max = 2}} end
local gate_tint, return_tint, port_tint = {0.75, 0.62, 1.00}, {0.62, 0.90, 1.00}, {0.85, 0.75, 1.00}
local feeder_tints = {["ds-gate-feeder"] = {0.60, 0.90, 1.00}, ["ds-niobium-gate-feeder"] = {0.72, 0.62, 1.00}}

-- A vanilla picture at another size.
local function scaled(layers, factor, tint)
  local copy = {layers = table.deepcopy(layers)}
  for _, layer in pairs(copy.layers) do
    layer.scale = (layer.scale or 1) * factor
    local shift = layer.shift or {0, 0}
    layer.shift = {shift[1] * factor, shift[2] * factor}
    layer.line_length = nil
  end
  u.tint(copy, tint)
  return copy
end
local function box(half) return {{-half, -half}, {half, half}} end

local function container(name, half, icon, tint, picture, slots, health)
  local entity = table.deepcopy(data.raw.container["steel-chest"])
  entity.name = name
  entity.icons, entity.icon = {{icon = icon, tint = tint}}, nil
  entity.minable = {mining_time = 1, result = name}
  entity.fast_replaceable_group, entity.next_upgrade, entity.water_reflection, entity.circuit_connector = nil, nil, nil, nil
  entity.circuit_wire_max_distance = 0
  entity.max_health = health
  entity.corpse, entity.dying_explosion = "big-remnants", "massive-explosion"
  entity.collision_box, entity.selection_box = box(half - 0.1), box(half)
  entity.picture = picture
  entity.inventory_size = slots
  data:extend({entity})
  return entity
end

local reactor = data.raw["fusion-reactor"]["fusion-reactor"].graphics_set
local arch = table.deepcopy(reactor.structure.layers)
for _, layer in pairs(reactor.working_light_pictures.layers) do arch[#arch + 1] = table.deepcopy(layer) end
local reactor_icon = data.raw["fusion-reactor"]["fusion-reactor"].icon

local main = container("ds-gate", 6, reactor_icon, gate_tint, scaled(arch, 2, gate_tint), 20, 10000)
main.surface_conditions = shattered_only()
main.minable.mining_time = 5
local arrival = container("ds-return-gate", 6, reactor_icon, return_tint, scaled(arch, 2, return_tint), 10, 10000)
arrival.minable = nil
arrival.flags = {"placeable-neutral", "not-deconstructable", "not-blueprintable"}
local roboport = data.raw.roboport.roboport
container("ds-cargo-port", 2, roboport.icon, port_tint, scaled(roboport.base.layers, 1, port_tint), 48, 1000)

local collector = data.raw["lightning-attractor"]["lightning-collector"]
for name, kind in pairs(gate.feeders) do
  local entity = table.deepcopy(data.raw["electric-energy-interface"]["electric-energy-interface"])
  entity.name = name
  entity.localised_name = nil
  entity.icons = {{icon = collector.icon, tint = feeder_tints[name]}}
  entity.flags = {"placeable-neutral", "player-creation"}
  entity.hidden = nil
  entity.subgroup = nil
  entity.minable = {mining_time = 1, result = name}
  entity.max_health = 1000
  entity.collision_box, entity.selection_box = box(1.4), box(1.5)
  entity.gui_mode = "none"
  entity.allow_copy_paste = false
  -- Two charges of room, so that the draw never pauses between two visits of the script.
  entity.energy_source =
  {
    type = "electric", usage_priority = "secondary-input", buffer_capacity = kind.watts * gate.interval / 60 * 2 .. "J",
    input_flow_limit = kind.watts .. "W", output_flow_limit = "0W"
  }
  entity.energy_production, entity.energy_usage = "0W", "0W"
  entity.picture = scaled(collector.chargable_graphics.picture.layers, 1.4, feeder_tints[name])
  entity.surface_conditions = shattered_only()
  data:extend({entity})
end

------------------------------------------------------------------ items
data:extend({{type = "item-subgroup", name = "ds-gate", group = "production", order = "z[ds]-g"}})
local function item(name, icon, tint, order, stack, place, weight)
  data:extend(
  {
    {
      type = "item", name = name, icons = {{icon = icon, tint = tint}}, subgroup = "ds-gate", order = order, stack_size = stack,
      place_result = place and name or nil, weight = weight
    }
  })
end
item("ds-bank-capacitor", data.raw.item["supercapacitor"].icon, gate_tint, "a", 50)
item("ds-gate", reactor_icon, gate_tint, "b", 1, true, 1000000)
item("ds-gate-feeder", collector.icon, feeder_tints["ds-gate-feeder"], "c", 10, true)
item("ds-niobium-gate-feeder", collector.icon, feeder_tints["ds-niobium-gate-feeder"], "d", 10, true)
item("ds-cargo-port", roboport.icon, port_tint, "e", 10, true)
item("ds-gate-lining", data.raw.item["low-density-structure"].icon, {0.90, 0.86, 0.70}, "f", 1, false, 1000000)
item("ds-gate-igniter", data.raw.item["nuclear-fuel"].icon, {1.00, 0.70, 0.45}, "g", 10)

------------------------------------------------------------------ recipes
u.building("ds-bank-capacitor", 20, {I("supercapacitor", 5), I("superconductor", 10), I("ds-platinum", 2), I("ds-superalloy", 2)})
u.building("ds-gate", 120, {I("ds-bank-capacitor", 100), I("superconductor", 1000), I("ds-titanium", 1000), I("ds-platinum", 300), I("ds-superalloy", 300)})
u.building("ds-gate-feeder", 30, {I("ds-bank-capacitor", 10), I("superconductor", 100), I("ds-titanium", 100), I("ds-superalloy", 20)})
u.building("ds-niobium-gate-feeder", 30, {I("ds-gate-feeder", 1), I("ds-niobium", 200), I("superconductor", 100)})
u.building("ds-cargo-port", 30, {I("ds-bank-capacitor", 5), I("ds-titanium", 100), I("superconductor", 50), I("processing-unit", 50)})
u.building("ds-gate-lining", 60, {I("ds-zirconium", 1000), I("ds-titanium", 200)}, {auto_recycle = false})
u.building("ds-gate-igniter", 60, {I("ds-plutonium", 100), I("explosives", 50), I("ds-bank-capacitor", 5)}, {auto_recycle = false})

------------------------------------------------------------------ technologies
local base, packs = "__base__/graphics/technology/", "alcspumeyr"
local before = {"ds-relict-science-pack", "ds-superconducting-lines", "ds-superalloy"}
u.tech("ds-capacitor-bank", base .. "electric-energy-acumulators.png", gate_tint, 3000, 60, packs, before, {"ds-bank-capacitor", "ds-gate-feeder"})
table.insert(data.raw.technology["ds-gate"].prerequisites, "ds-capacitor-bank")
u.unlock("ds-gate", "ds-gate")
u.tech("ds-gate-cargo", base .. "logistic-system.png", port_tint, 2000, 60, packs, {"ds-gate"}, {"ds-cargo-port"})
u.tech("ds-niobium-gate-feeder", "ds-niobium-gate-feeder", nil, 1000, 60, packs, {"ds-niobium-lines"}, {"ds-niobium-gate-feeder"})
u.tech("ds-gate-lining", "ds-gate-lining", nil, 1000, 60, packs, {"ds-zirconium-refining"}, {"ds-gate-lining"})
u.tech("ds-gate-igniter", "ds-gate-igniter", nil, 1000, 60, packs, {"ds-plutonium-refining"}, {"ds-gate-igniter"})
