-- Voltage tiers, transformers and overload.
local shared = require("shared")
local registry = require("scripts.registry")
local stops = require("scripts.stops")

local voltage = {}
local wire = defines.wire_connector_id
local GRID = "ds-grid"

function voltage.init()
  storage.voltage = storage.voltage or
  {
    poles = registry.new(), machines = registry.new(), transformers = {},
    nets = {}, building = {}, phase = "poles", heat = {}, next_slot = 0, free_slots = {}
  }
  -- Poles that survived a burnout, by unit number, with the tick of the burnout.
  storage.voltage.burned = storage.voltage.burned or {}
end

local function grid_surface()
  local surface = game.surfaces[GRID]
  if surface then return surface end
  surface = game.create_surface(GRID, {width = 2, height = 2, default_enable_all_autoplace_controls = false})
  surface.generate_with_lab_tiles = true
  for _, force in pairs(game.forces) do force.set_surface_hidden(surface, true) end
  return surface
end

function voltage.is_transformer(name) return shared.transformers[name] ~= nil end

------------------------------------------------------------------ transformers
local function build_transformer(entity)
  local v = storage.voltage
  local surface = grid_surface()
  local slot = table.remove(v.free_slots)
  if not slot then slot = v.next_slot v.next_slot = slot + 1 end
  local x, y = (slot % 128) * 16, math.floor(slot / 128) * 8
  local area = {{x - 4, y - 4}, {x + 12, y + 4}}
  surface.request_to_generate_chunks({x, y}, 1)
  surface.force_generate_chunk_requests()
  for _, leftover in pairs(surface.find_entities(area)) do leftover.destroy() end

  local function place(name, px)
    local created = surface.create_entity{name = name, position = {px, y}, force = entity.force}
    created.destructible = false
    return created
  end
  local in_pole, out_pole = place("ds-grid-pole", x), place("ds-grid-pole", x + 8)
  local input, output = place(entity.name .. "-input", x), place(entity.name .. "-output", x + 8)
  input.energy, output.energy = 0, 0

  local function join(side, pole)
    entity.get_wire_connector(side, true).connect_to(pole.get_wire_connector(wire.pole_copper, true), false, defines.wire_origin.script)
  end
  join(wire.power_switch_left_copper, in_pole)
  join(wire.power_switch_right_copper, out_pole)
  entity.power_switch_state = false
  entity.operable = false

  v.transformers[entity.unit_number] =
  {
    entity = entity, slot = slot, input = input, output = output, poles = {in_pole, out_pole}, ready = false
  }
  voltage.check_transformer(v.transformers[entity.unit_number])
end

local function remove_transformer(unit)
  local v = storage.voltage
  local t = v.transformers[unit]
  if not t then return end
  for _, part in pairs({t.input, t.output, t.poles[1], t.poles[2]}) do
    if part.valid then part.destroy() end
  end
  v.free_slots[#v.free_slots + 1] = t.slot
  v.transformers[unit] = nil
end

local function side_tier(entity, side)
  local connector = entity.get_wire_connector(side, false)
  if not connector then return nil end
  for _, connection in pairs(connector.connections) do
    local tier = shared.pole_tiers[connection.target.owner.name]
    if tier then return tier end
  end
end

function voltage.check_transformer(t)
  local entity = t.entity
  -- A closed switch would join the two networks directly, so it is kept open and off the circuit network.
  for _, side in pairs({wire.circuit_red, wire.circuit_green}) do
    local connector = entity.get_wire_connector(side, false)
    if connector then connector.disconnect_all() end
  end
  if entity.power_switch_state then entity.power_switch_state = false end
  local spec = shared.transformers[entity.name]
  local from, to = side_tier(entity, wire.power_switch_left_copper), side_tier(entity, wire.power_switch_right_copper)
  t.ready = (from == spec.low and to == spec.high) or (from == spec.high and to == spec.low)
  if t.ready then
    entity.custom_status = {diode = defines.entity_status_diode.green,
      label = {"ds-status.transforming", {"ds-tier." .. shared.tier_keys[from]}, {"ds-tier." .. shared.tier_keys[to]}}}
  else
    entity.custom_status = {diode = defines.entity_status_diode.yellow,
      label = {"ds-status.transformer-idle", {"ds-tier." .. shared.tier_keys[spec.low]}, {"ds-tier." .. shared.tier_keys[spec.high]}}}
  end
end

function voltage.transfer()
  for _, t in pairs(storage.voltage.transformers) do
    if t.ready and t.entity.valid and t.input.valid and t.output.valid then
      local stored = t.input.energy
      if stored > 0 then
        local efficiency = shared.transformers[t.entity.name].efficiency or shared.transformer_efficiency
        local room = (t.output.electric_buffer_size - t.output.energy) / efficiency
        local moved = math.min(stored, room)
        if moved > 0 then
          t.input.energy = stored - moved
          t.output.energy = t.output.energy + moved * efficiency
        end
      end
    end
  end
end

function voltage.check_transformers()
  for unit, t in pairs(storage.voltage.transformers) do
    if t.entity.valid then voltage.check_transformer(t) else remove_transformer(unit) end
  end
end

------------------------------------------------------------------ poles
-- Cut copper wires that join different voltages, directly or through a closed power switch.
local function cut_mismatched(pole, tier)
  local connector = pole.get_wire_connector(wire.pole_copper, false)
  if not connector then return end
  for _, connection in pairs(connector.connections) do
    local owner = connection.target.owner
    local other = shared.pole_tiers[owner.name]
    if other and other ~= tier then
      connector.disconnect_from(connection.target)
      pole.surface.create_entity{name = "spark-explosion", position = pole.position}
    elseif owner.type == "power-switch" and not shared.transformers[owner.name] and owner.power_switch_state then
      local left, right = side_tier(owner, wire.power_switch_left_copper), side_tier(owner, wire.power_switch_right_copper)
      if left and right and left ~= right then owner.power_switch_state = false end
    end
  end
end

local function visit_pole(unit, pole)
  local v = storage.voltage
  if not pole.valid then registry.remove(v.poles, unit) return end
  local tier = shared.pole_tiers[pole.name]
  cut_mismatched(pole, tier)
  local network = pole.electric_network -- its id differs from the older electric_network_id property
  if network then
    local id = network.id
    local net = v.building[id]
    if not net then net = {tier = tier, pole = pole} v.building[id] = net end
    if v.burned[unit] then net.burned = math.max(net.burned or 0, v.burned[unit]) end
  end
end

-- Watts moved through a network over the last five seconds, and the lowest network id as a stable key.
local function network_load(pole, seen)
  local sub = pole.electric_network
  local parent = sub and sub.parent_network
  if not parent then return nil end
  local key = sub.id
  for _, part in pairs(parent.sub_networks) do
    if seen[part.id] then return nil end
    if part.id < key then key = part.id end
  end
  for _, part in pairs(parent.sub_networks) do seen[part.id] = true end
  -- Averaged, because transformers draw in pulses.
  local statistics, joules_per_tick = parent.statistics, 0
  for name in pairs(statistics.output_counts) do
    joules_per_tick = joules_per_tick + statistics.get_flow_count{name = name, category = "output", precision_index = defines.flow_precision_index.five_seconds}
  end
  return joules_per_tick * 60, key
end

-- A random share of the network's poles dies. The rest are marked, so they do not burn again until the load has dropped.
local function burn_out(pole, load, limit)
  local v, networks, poles = storage.voltage, {}, {}
  for _, part in pairs(pole.electric_network.parent_network.sub_networks) do networks[part.id] = true end
  for _, entry in pairs(v.poles.list) do
    local candidate = entry.data
    if candidate.valid and candidate.electric_network and networks[candidate.electric_network.id] then poles[#poles + 1] = candidate end
  end
  local share = math.min(shared.overload.most, shared.overload.loss_per_excess * (load / limit - 1))
  local losses = math.max(1, math.floor(#poles * share + 0.5))
  local force, surface, position = pole.force, pole.surface, pole.position
  local ghosts = force.create_ghost_on_entity_death
  force.create_ghost_on_entity_death = true
  for index = 1, losses do
    local pick = math.random(index, #poles)
    poles[index], poles[pick] = poles[pick], poles[index]
    poles[index].die()
  end
  force.create_ghost_on_entity_death = ghosts
  for index = losses + 1, #poles do v.burned[poles[index].unit_number] = game.tick end
  force.print({"ds-message.burned-out", losses, #poles, "[gps=" .. math.floor(position.x) .. "," .. math.floor(position.y) .. "," .. surface.name .. "]"})
end

local function check_overload()
  local v = storage.voltage
  local seen, heat, calm, recovered = {}, {}, {}, {}
  for _, net in pairs(v.nets) do
    local capacity = shared.capacity_mw[net.tier]
    if capacity and net.pole.valid then
      local load, key = network_load(net.pole, seen)
      if load and load > capacity * 1e6 * shared.overload.tolerance then
        local level = (v.heat[key] or 0) + 1
        heat[key] = level
        local text = {"ds-message.overload", {"ds-tier." .. shared.tier_keys[net.tier]}, string.format("%.1f", load / 1e6), capacity}
        for _, player in pairs(net.pole.force.players) do
          player.add_custom_alert(net.pole, {type = "virtual", name = "signal-alert"}, text, true)
        end
        local resting = net.burned and game.tick - net.burned < shared.overload.repeat_ticks
        if level > shared.overload.warning_checks and not resting and settings.global["ds-overload-burnout"].value then
          burn_out(net.pole, load, capacity * 1e6)
          heat[key] = nil
        end
      elseif load and next(v.burned) then
        -- A network that has just split starts with empty statistics, so one low reading proves nothing.
        calm[key] = (v.calm and v.calm[key] or 0) + 1
        if calm[key] >= shared.overload.calm_checks then
          for _, part in pairs(net.pole.electric_network.parent_network.sub_networks) do recovered[part.id] = true end
        end
      end
    end
  end
  v.heat, v.calm = heat, calm
  for unit in pairs(v.burned) do
    local pole = registry.get(v.poles, unit)
    if not (pole and pole.valid) or pole.electric_network and recovered[pole.electric_network.id] then v.burned[unit] = nil end
  end
end

------------------------------------------------------------------ machines
-- What a network has on offer: 0 nothing, 1 some, 2 enough for at least half its demand.
local function supply_level(sub)
  local parent = sub.parent_network
  if not parent then return 0 end
  local flow = parent.flow_last_tick
  local available = flow.maximum_production * 60 + flow.accumulator_energy
  if available <= 0 then return 0 end
  return available >= flow.maximum_consumption * 30 and 2 or 1
end

local function visit_machine(unit, machine)
  local v = storage.voltage
  if not machine.valid then registry.remove(v.machines, unit) return end
  local lowest = shared.machine_tiers[machine.name]
  local right, wrong = nil, nil
  local networks = machine.electric_networks
  if networks then
    for _, network in pairs(networks) do
      local net = v.nets[network.id]
      if not net or net.tier >= lowest then right = right or network
      else wrong = net.tier v.wrong_network = network end
    end
  end
  -- Under two grids at once, the right one has to be a real supply and not a lone pole.
  local acceptable = right ~= nil
  if right and wrong and v.wrong_network.valid and supply_level(v.wrong_network) > 0 then acceptable = supply_level(right) == 2 end
  v.wrong_network = nil
  if wrong and not acceptable then
    stops.stop(machine, "voltage",
      {"ds-status.wrong-voltage", {"ds-tier." .. shared.tier_keys[wrong]}, voltage.needs_text(lowest)}, "utility/electricity_icon", "voltage-" .. wrong)
  else
    stops.resume(machine, "voltage")
  end
end

function voltage.needs_text(lowest)
  local tier = {"ds-tier." .. shared.tier_keys[lowest]}
  if lowest >= #shared.tier_keys then return tier end
  return {"ds-tooltip.voltage-or-higher", tier}
end

-- One slice of the sweep. A full sweep takes about two seconds at any factory size.
function voltage.sweep()
  local v = storage.voltage
  if not settings.global["ds-voltage-enabled"].value then return end
  local set = v[v.phase]
  if registry.walk(set, math.max(20, math.ceil(#set.list / 12)), v.phase == "poles" and visit_pole or visit_machine) then
    if v.phase == "poles" then
      v.nets, v.building, v.phase = v.building, {}, "machines"
    else
      v.phase = "poles"
      if game.tick >= (v.next_load_check or 0) then
        v.next_load_check = game.tick + 300
        check_overload()
      end
    end
  end
end

function voltage.release_all()
  for _, entry in pairs(storage.voltage.machines.list) do
    if entry.data.valid then stops.resume(entry.data, "voltage") end
  end
end

------------------------------------------------------------------ registration
function voltage.on_built(entity)
  local v = storage.voltage
  if shared.transformers[entity.name] then build_transformer(entity) return true end
  if entity.surface.platform then return false end -- platforms have one built-in supply
  if shared.pole_tiers[entity.name] then
    registry.add(v.poles, entity.unit_number, entity)
    if settings.global["ds-voltage-enabled"].value and game.tick > 0 then cut_mismatched(entity, shared.pole_tiers[entity.name]) end
    return true
  end
  if shared.machine_tiers[entity.name] then
    registry.add(v.machines, entity.unit_number, entity)
    return true
  end
  return false
end

function voltage.on_removed(unit)
  registry.remove(storage.voltage.poles, unit)
  storage.voltage.burned[unit] = nil
  registry.remove(storage.voltage.machines, unit)
  remove_transformer(unit)
end

function voltage.names()
  local names = {}
  for name in pairs(shared.pole_tiers) do names[#names + 1] = name end
  for name in pairs(shared.machine_tiers) do names[#names + 1] = name end
  for name in pairs(shared.transformers) do names[#names + 1] = name end
  return names
end

return voltage
