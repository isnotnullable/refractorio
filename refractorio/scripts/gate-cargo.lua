-- Cargo ports move items between the gate and the return gates, paid for by weight from the bank.
local gate = require("shared").gate
local core = require("scripts.gate-core")
local cargo = {}

function cargo.on_built(entity)
  if entity.name ~= "ds-cargo-port" then return false end
  storage.gate.ports[entity.unit_number] = {entity = entity, mode = "send", credit = 0}
  cargo.link()
  return true
end

function cargo.on_removed(unit) storage.gate.ports[unit] = nil end

-- `side` is home, away or nil when no gate is near. A port at a return gate serves that dimension; one at home has it chosen.
local function link(port)
  local entity = port.entity
  local st, target = core.state(entity.force), core.gate_of(entity.force)
  port.side = nil
  if target and core.near(entity, target, gate.port_range) then
    port.side = "home"
    if not (port.element and st.dims[port.element]) then port.element = st.order[1] end
  else
    local d, _, owner = core.dimension_at(entity.surface_index)
    if d and d.ready and owner == entity.force and d.arrival.valid and core.near(entity, d.arrival, gate.port_range) then port.side, port.element = "away", d.element end
  end
  local label = {"ds-gate-status.port-idle", gate.port_range}
  if port.side and not port.element then label = {"ds-gate-status.port-waiting"}
  elseif port.side and st.broken then label = {"ds-gate-status.port-broken"}
  elseif port.side then label = {"ds-gate-status." .. port.side .. "-" .. port.mode, {"ds-gate-dimension." .. port.element}} end
  local running = port.side and port.element and not st.broken
  entity.custom_status = {diode = running and defines.entity_status_diode.green or defines.entity_status_diode.yellow, label = label}
end

function cargo.link()
  for unit, port in pairs(storage.gate.ports) do
    if port.entity.valid then link(port) else storage.gate.ports[unit] = nil end
  end
end

function cargo.configure(entity, element, mode)
  local port = storage.gate.ports[entity.unit_number]
  if not port then return false end
  if mode == "send" or mode == "receive" then port.mode = mode end
  if element and port.side == "home" and core.state(entity.force).dims[element] then port.element = element end
  link(port)
  return true
end

-- The bank keeps what a return costs: the dearest among this dimension and those where someone of the force is now.
function cargo.reserve(force, dimension)
  local reserve = core.crossing(dimension)
  for _, player in pairs(force.players) do
    local d, _, owner = core.dimension_at(player.physical_surface_index)
    if d and owner == force then reserve = math.max(reserve, core.crossing(d)) end
  end
  return reserve
end

local function same(a, b) return a.name == b.name and a.quality == b.quality end

-- Moves part of a stack and returns how many went over.
local function move_stack(stack, inventory, count)
  local moved = 0
  for _, fresh in ipairs({false, true}) do -- first onto stacks that exist, then into empty slots
    for index = 1, #inventory do
      if moved >= count or not stack.valid_for_read then return moved end
      local target = inventory[index]
      if target.valid_for_read ~= fresh and (fresh or same(target, stack) and target.count < target.prototype.stack_size) then
        local before = stack.count
        target.transfer_stack(stack, count - moved)
        moved = moved + before - (stack.valid_for_read and stack.count or 0)
      end
    end
  end
  return moved
end

local function run(st, sender, receiver, spare)
  local from, to = sender.entity.get_inventory(defines.inventory.chest), receiver.entity.get_inventory(defines.inventory.chest)
  local spent = 0
  if from.is_empty() then return end
  for index = 1, #from do
    local stack = from[index]
    -- A full receiver is where a supply line rests, so ask it before looking at every slot.
    if stack.valid_for_read and to.can_insert{name = stack.name, quality = stack.quality, count = 1} then
      local weight = stack.prototype.weight
      -- An item heavier than a second's rate still goes, and the port then waits until it has made up for it.
      local credit = math.min(sender.credit, receiver.credit)
      if credit <= 0 then break end
      local count = math.min(stack.count, math.max(1, math.floor(credit / weight)), math.floor((spare - spent) / (weight * gate.port_energy)))
      if count > 0 then
        local moved = move_stack(stack, to, count)
        spent = spent + moved * weight * gate.port_energy
        sender.credit = sender.credit - moved * weight
        receiver.credit = receiver.credit - moved * weight
      end
    end
  end
  st.bank = st.bank - spent
  return spent
end

-- Once a second.
function cargo.tick()
  local lists = {}
  for _, port in pairs(storage.gate.ports) do
    if port.entity.valid and port.side and port.element then
      port.credit = math.min(port.credit + gate.port_rate, gate.port_rate)
      local lane = port.entity.force_index .. "/" .. port.element .. "/" .. port.side .. "/" .. port.mode
      lists[lane] = lists[lane] or {}
      table.insert(lists[lane], port)
    end
  end
  if not next(lists) then return end
  for index, st in pairs(storage.gate.forces) do
    if st.entity and st.entity.valid and not st.broken then
      local force = game.forces[index]
      for _, element in ipairs(st.order) do
        local lane = index .. "/" .. element .. "/"
        for _, way in ipairs({{"home/send", "away/receive"}, {"away/send", "home/receive"}}) do
          for _, sender in ipairs(lists[lane .. way[1]] or {}) do
            for _, receiver in ipairs(lists[lane .. way[2]] or {}) do
              local spare = st.bank - cargo.reserve(force, st.dims[element])
              if spare > 0 then run(st, sender, receiver, spare) end
            end
          end
        end
      end
    end
  end
end

return cargo
