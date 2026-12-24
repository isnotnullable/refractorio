local u = require("prototypes.util")
local shared = require("shared")

data:extend(
{
  {type = "recipe-category", name = "ds-crushing"},
  {type = "recipe-category", name = "ds-washing"},
  {type = "recipe-category", name = "ds-separation"},
  {type = "recipe-category", name = "ds-electrolysis"},
  {type = "recipe-category", name = "ds-cooling"},
  {type = "item-subgroup", name = "ds-ore-machines", group = "production", order = "d[ds]"}
})

------------------------------------------------------------------ ore processing
local function machine(source, name, tint, category, energy, order)
  local entity = u.copy_entity("assembling-machine", source, name, tint, {"graphics_set"})
  entity.crafting_categories = {category}
  entity.energy_usage = energy
  entity.crafting_speed = 1
  data:extend({entity, u.copy_item(source, name, tint, {subgroup = "ds-ore-machines", order = order})})
end

machine("assembling-machine-1", "ds-jaw-crusher", {0.75, 0.62, 0.50}, "ds-crushing", "90kW", "a")
machine("chemical-plant", "ds-ore-washer", {0.55, 0.80, 1.00}, "ds-washing", "200kW", "b")
machine("centrifuge", "ds-ore-centrifuge", {1.00, 0.78, 0.45}, "ds-separation", "500kW", "c")
machine("chemical-plant", "ds-electrolyser", {0.80, 0.60, 1.00}, "ds-electrolysis", "1MW", "d")

------------------------------------------------------------------ power
local function transformer(name, tint, order)
  local entity = u.copy_entity("power-switch", "power-switch", name, tint, {"power_on_animation"})
  entity.wire_max_distance = 30
  data:extend({entity, u.copy_item("power-switch", name, tint, {subgroup = "energy-pipe-distribution", order = order, stack_size = 20})})
end
transformer("ds-transformer-mv", {0.55, 0.85, 1.00}, "a[energy]-e")
transformer("ds-transformer-hv", {1.00, 0.60, 0.45}, "a[energy]-f")

local tower_tint = {1.00, 0.72, 0.60}
local tower = u.copy_entity("electric-pole", "big-electric-pole", "ds-high-voltage-tower", tower_tint, {"pictures"})
-- Kept replaceable with big poles, so that a line can be upgraded in place.
tower.fast_replaceable_group = "big-electric-pole"
data:extend({tower, u.copy_item("big-electric-pole", "ds-high-voltage-tower", tower_tint, {order = "a[energy]-c[big-electric-pole]-h"})})

local hidden_flags = {"not-on-map", "not-blueprintable", "not-deconstructable", "not-selectable-in-game", "placeable-off-grid", "not-flammable", "not-repairable", "not-upgradable", "not-in-kill-statistics"}
local empty = {filename = "__core__/graphics/empty.png", size = 1}

local function interface(name, priority, buffer, limit_key, limit, usage)
  local entity =
  {
    type = "electric-energy-interface",
    name = name,
    icon = "__base__/graphics/icons/accumulator.png",
    flags = hidden_flags,
    hidden = true,
    max_health = 1,
    collision_box = {{-0.3, -0.3}, {0.3, 0.3}},
    collision_mask = {layers = {}},
    selectable_in_game = false,
    energy_source = {type = "electric", usage_priority = priority, buffer_capacity = buffer, render_no_power_icon = false, render_no_network_icon = false},
    energy_production = "0W",
    energy_usage = usage or "0W",
    picture = empty
  }
  entity.energy_source[limit_key] = limit
  data:extend({entity})
end

for name, spec in pairs(shared.transformers) do
  -- Buffers hold two transfer intervals at full rating.
  local buffer = (spec.mw * 1000 * shared.transformer_interval / 60 * 2) .. "kJ"
  interface(name .. "-input", "secondary-input", buffer, "input_flow_limit", spec.mw .. "MW")
  interface(name .. "-output", "secondary-output", buffer, "output_flow_limit", spec.mw .. "MW")
end

data:extend(
{
  {
    -- Lives on a hidden surface and joins a transformer terminal to its energy interface.
    type = "electric-pole",
    name = "ds-grid-pole",
    icon = "__base__/graphics/icons/small-electric-pole.png",
    flags = hidden_flags,
    hidden = true,
    max_health = 1,
    collision_box = {{-0.1, -0.1}, {0.1, 0.1}},
    collision_mask = {layers = {}},
    selectable_in_game = false,
    maximum_wire_distance = 1,
    supply_area_distance = 1.5,
    auto_connect_up_to_n_wires = 0,
    draw_copper_wires = false,
    draw_circuit_wires = false,
    pictures = {filename = "__core__/graphics/empty.png", size = 1, direction_count = 1},
    connection_points = {{wire = {copper = {0, 0}}, shadow = {copper = {0, 0}}}}
  }
})

------------------------------------------------------------------ cold chain
local cold = {0.60, 0.85, 1.00}

local chest = u.copy_entity("container", "steel-chest", "ds-refrigerated-chest", cold, {"picture"})
-- Vanilla chests are barred from platforms; the copy must be too.
chest.surface_conditions = {{property = "gravity", min = 0.1}}
data:extend({chest, u.copy_item("steel-chest", "ds-refrigerated-chest", cold, {order = "a[items]-d[refrigerated]"})})
interface("ds-chest-chiller", "secondary-input", "100kJ", "input_flow_limit", "200kW", "100kW")

local wagon = u.copy_entity("cargo-wagon", "cargo-wagon", "ds-refrigerated-wagon", cold, {"pictures", "horizontal_doors", "vertical_doors"})
wagon.inventory_size = 30
data:extend({wagon, u.copy_item("cargo-wagon", "ds-refrigerated-wagon", cold, {order = "c[rolling-stock]-b[cargo-wagon]-r"})})

-- Works only on platforms. scripts/cooling.lua counts how many of a platform's bays are cooled.
local bay = u.copy_entity("cargo-bay", "cargo-bay", "ds-cooled-cargo-bay", cold, {"graphics_set", "platform_graphics_set"})
bay.surface_conditions = {{property = "gravity", min = 0, max = 0}}
data:extend({bay, u.copy_item("cargo-bay", "ds-cooled-cargo-bay", cold, {order = "z[ds]-c"})})
interface("ds-bay-chiller", "secondary-input", "1MJ", "input_flow_limit", "2MW", "1MW")

-- The vault is a container drawn as a storage tank. A hidden machine under it runs the coolant loop.
local vault_tint = {0.45, 0.65, 1.00}
local vault = u.copy_entity("container", "steel-chest", "ds-cryogenic-vault", vault_tint)
vault.icons = {{icon = "__base__/graphics/icons/storage-tank.png", tint = vault_tint}}
vault.collision_box = {{-1.2, -1.2}, {1.2, 1.2}}
vault.selection_box = {{-1.5, -1.5}, {1.5, 1.5}}
vault.surface_conditions = {{property = "gravity", min = 0.1}}
vault.inventory_size = 120
vault.max_health = 500
vault.picture = table.deepcopy(data.raw["storage-tank"]["storage-tank"].pictures.picture)
if vault.picture.sheets then
  vault.picture = {layers = vault.picture.sheets}
  for _, layer in pairs(vault.picture.layers) do layer.frames = nil end
end
u.tint(vault.picture, vault_tint)
vault.circuit_connector = nil
data:extend({vault, u.copy_item("steel-chest", "ds-cryogenic-vault", vault_tint,
  {icons = table.deepcopy(vault.icons), order = "a[items]-e[cryogenic]", stack_size = 10})})

local tank_covers = data.raw["assembling-machine"]["chemical-plant"].fluid_boxes[1].pipe_covers
data:extend(
{
  {
    type = "assembling-machine",
    name = "ds-vault-chiller",
    icon = "__base__/graphics/icons/storage-tank.png",
    flags = hidden_flags,
    hidden = true,
    max_health = 1,
    collision_box = {{-1.2, -1.2}, {1.2, 1.2}},
    collision_mask = {layers = {}},
    selectable_in_game = false,
    crafting_categories = {"ds-cooling"},
    crafting_speed = 1,
    fixed_recipe = "ds-vault-cooling",
    energy_usage = "500kW",
    energy_source = {type = "electric", usage_priority = "secondary-input"},
    fluid_boxes =
    {
      {production_type = "input", volume = 200, pipe_covers = tank_covers, pipe_connections = {{flow_direction = "input", direction = defines.direction.north, position = {-1, -1}}}},
      {production_type = "output", volume = 200, pipe_covers = tank_covers, pipe_connections = {{flow_direction = "output", direction = defines.direction.south, position = {1, 1}}}}
    }
  },
  {
    type = "recipe",
    name = "ds-vault-cooling",
    icon = "__base__/graphics/icons/storage-tank.png",
    hidden = true,
    enabled = true,
    hide_from_player_crafting = true,
    allow_productivity = false,
    allow_quality = false,
    categories = {"ds-cooling"},
    energy_required = 10,
    ingredients = {{type = "fluid", name = "fluoroketone-cold", amount = 10, ignored_by_stats = 10}},
    results = {{type = "fluid", name = "fluoroketone-hot", amount = 10, temperature = 180, ignored_by_stats = 10}}
  }
})

------------------------------------------------------------------ space temperature
local heater_tint = {1.00, 0.72, 0.55}
local heater = u.copy_entity("reactor", "heating-tower", "ds-electric-heater", heater_tint, {"picture"})
heater.surface_conditions = nil
heater.consumption = "2MW"
heater.energy_source = {type = "electric", usage_priority = "secondary-input"}
heater.heat_buffer.max_temperature = 500
data:extend({heater, u.copy_item("heating-tower", "ds-electric-heater", heater_tint, {order = "z[ds]-a"})})

local radiator_tint = {0.92, 0.96, 1.00}
local panel = data.raw["solar-panel"]["solar-panel"]
local radiator =
{
  type = "simple-entity-with-owner",
  name = "ds-radiator",
  icons = {{icon = "__base__/graphics/icons/solar-panel.png", tint = radiator_tint}},
  flags = {"placeable-neutral", "player-creation"},
  minable = {mining_time = 0.2, result = "ds-radiator"},
  max_health = 200,
  collision_box = table.deepcopy(panel.collision_box),
  selection_box = table.deepcopy(panel.selection_box),
  picture = table.deepcopy(panel.picture),
  surface_conditions = {{property = "gravity", min = 0, max = 0}}
}
u.tint(radiator.picture, radiator_tint)
data:extend({radiator, u.copy_item("solar-panel", "ds-radiator", radiator_tint, {order = "z[ds]-b"})})

------------------------------------------------------------------ prospecting
local radar_tint = {0.65, 1.00, 0.70}
local radar = u.copy_entity("radar", "radar", "ds-prospector-radar", radar_tint, {"pictures"})
radar.energy_usage = "600kW"
radar.energy_per_sector = "6MJ"
radar.max_distance_of_sector_revealed = 24
radar.max_distance_of_nearby_sector_revealed = 2
data:extend({radar, u.copy_item("radar", "ds-prospector-radar", radar_tint, {order = "d[radar]-b"})})

local drill_tint = {0.75, 0.85, 1.00}
local drill = u.copy_entity("mining-drill", "big-mining-drill", "ds-deep-drill", drill_tint, {"graphics_set", "wet_mining_graphics_set"})
drill.resource_categories = {"ds-deep"}
drill.resource_drain_rate_percent = nil
drill.drops_full_belt_stacks = nil
drill.mining_speed = 3
drill.energy_usage = "600kW"
drill.module_slots = 3
data:extend({drill, u.copy_item("big-mining-drill", "ds-deep-drill", drill_tint, {order = "a[items]-d[deep-drill]"})})
-- The big drill of Vulcanus halves the ore it uses, so it does not reach deep ore.

local terminal = u.copy_entity("constant-combinator", "constant-combinator", "ds-survey-terminal", radar_tint, {"sprites"})
data:extend({terminal, u.copy_item("constant-combinator", "ds-survey-terminal", radar_tint, {order = "c[combinators]-z[survey]"})})

local function selection(color)
  return {border_color = color, mode = {"any-entity"}, cursor_box_type = "entity", entity_type_filters = {"resource"}}
end
data:extend(
{
  {
    type = "selection-tool",
    name = "ds-sampling-kit",
    icon = u.icons .. "sampling-kit.png",
    subgroup = "tool",
    order = "z[ds]-a",
    stack_size = 1,
    flags = {"not-stackable"},
    select = selection({0.4, 1, 0.5}),
    alt_select = selection({0.4, 1, 0.5})
  },
  {
    type = "custom-input",
    name = "ds-toggle-explore",
    key_sequence = "CONTROL + SHIFT + E",
    action = "lua",
    include_selected_prototype = true
  }
})
