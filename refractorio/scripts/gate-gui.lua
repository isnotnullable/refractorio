-- The window beside the gate, the return gate and the cargo port. `view` turns the state into plain values;
-- everything below only draws those and passes clicks on to the actions in gate-core and gate-cargo.
local shared = require("shared")
local gate = shared.gate
local core = require("scripts.gate-core")
local cargo = require("scripts.gate-cargo")
local modifiers = require("scripts.gate-modifiers")
local gui = {}
local PANEL = "ds-gate-panel"
local symbols = {}
for _, element in pairs(require("elements")) do symbols[element.key] = element.symbol end

local function terajoules(value) return {"ds-gate-window.tj", string.format("%.2f", value / 1e12)} end
local function gigawatts(value) return {"ds-gate-window.gw", string.format("%.1f", value / 1e9)} end
local function percent(value) return string.format("%.0f", value * 100) end

------------------------------------------------------------------ what a window shows
function gui.view(entity)
  local force = entity.force
  local st = core.state(force)
  local view = {bank = st.bank, broken = st.broken}
  if entity.name == "ds-cargo-port" then
    local port = storage.gate.ports[entity.unit_number]
    view.kind, view.dimensions = "port", {}
    for index, element in ipairs(st.order) do view.dimensions[index] = element end
    if port then view.side, view.element, view.mode = port.side, port.element, port.mode end
    if port and port.element and st.dims[port.element] then view.reserve = cargo.reserve(force, st.dims[port.element]) end
    return view
  end
  if entity.name == "ds-return-gate" then
    local d = core.dimension_at(entity.surface_index)
    view.kind = "return"
    if d then view.element, view.names, view.cost, view.chance = d.element, d.names, core.crossing(d), core.break_chance(st, d) end
    return view
  end
  if core.gate_of(force) ~= entity then view.kind = "idle" return view end
  if not core.charges(st) then view.kind = "waiting" return view end
  view.kind = "gate"
  view.leak, view.feed, view.lined, view.count = core.leak_rate(st) * 60, st.feed, st.lined, st.count
  view.level = st.feed / core.leak_rate(st)
  view.has_lining = not st.lined and core.held(entity, "ds-gate-lining") > 0
  view.missing = st.broken and core.missing_parts(force) or nil
  view.dimensions = {}
  for index, element in ipairs(st.order) do
    local d = st.dims[element]
    view.dimensions[index] = {element = element, names = d.names, cost = core.crossing(d), chance = core.break_chance(st, d), ready = d.ready or false, can = core.can_leave(force, element)}
  end
  view.price, view.lit = core.price(force)
  if view.price then
    view.element, view.advice = core.element(st), not st.dims[gate.elements[1]] and gate.elements[1] or nil
    view.elements, view.sway, view.chosen = {}, {}, #st.sway
    for index, key in ipairs(gate.elements) do view.elements[index] = {key = key, open = st.dims[key] ~= nil} end
    local on = {}
    for _, key in pairs(st.sway) do on[key] = true end
    for index, entry in ipairs(gate.sway) do view.sway[index] = {key = entry.key, found = core.discovered(force, entry.key), on = on[entry.key] or false} end
    view.odds = core.odds(force)
    view.need_sc, view.need_nb = core.feeders_needed(st, view.price, "ds-gate-feeder"), core.feeders_needed(st, view.price, "ds-niobium-gate-feeder")
    view.wait = core.time_to(st, view.price)
    view.igniter, view.has_igniter = st.igniter, core.held(entity, "ds-gate-igniter") > 0
    view.can, view.reason = core.can_open(force)
  end
  return view
end

------------------------------------------------------------------ drawing
local function label(parent, caption, style, tooltip)
  local element = parent.add{type = "label", caption = caption, style = style, tooltip = tooltip}
  element.style.single_line = false
  element.style.maximal_width = 400
  return element
end
local function heading(parent, key) label(parent, {"ds-gate-window." .. key}, "caption_label") end
local function button(parent, action, caption, enabled, tooltip, tags)
  tags = tags or {}
  tags.ds_gate = action
  return parent.add{type = "button", caption = caption, enabled = enabled, tooltip = tooltip, tags = tags}
end
local function name_of(element) return {"ds-gate-dimension." .. element} end
local function list_modifiers(parent, names)
  for _, name in ipairs(names) do
    local line = label(parent, modifiers.line(name))
    local good = false
    for _, entry in pairs(gate.good) do if entry.name == name then good = true end end
    line.style.font_color = good and {0.55, 0.95, 0.55} or {1, 0.55, 0.45}
  end
end

-- Captions that change all the time are refreshed in place; `live` maps their names to texts.
local function live_texts(view)
  local live = {bank = {"ds-gate-window.bank", terajoules(view.bank)}}
  if view.kind == "gate" then
    live.feed = {shared.beyond and "ds-gate-window.feed" or "ds-gate-window.feed-sc", gigawatts(view.feed), view.count.sc, view.count.nb}
    live.leak = {"ds-gate-window.leak", gigawatts(view.bank * view.leak / 60), percent(view.leak)}
    live.level = {"ds-gate-window.level", terajoules(view.level)}
    if view.price then
      live.wait = view.bank >= view.price and {"ds-gate-window.ready"} or view.wait and {"ds-gate-window.wait", string.format("%.1f", view.wait / 60)} or {"ds-gate-window.stalls"}
    end
    for _, d in ipairs(view.dimensions) do
      live["crossing-" .. d.element] = {"ds-gate-window.crossing", terajoules(d.cost), percent(d.chance)}
    end
  elseif view.kind == "return" and view.element then
    live.chance = view.broken and {"ds-gate-window.return-broken"} or view.chance > 0 and {"ds-gate-window.return-risk", percent(view.chance)} or {"ds-gate-window.return-safe"}
  end
  return live
end

-- Anything in here changes the layout or a button, so the window is drawn again.
local function signature(view)
  local parts = {view.kind, tostring(view.broken), tostring(view.can), tostring(view.has_lining), tostring(view.lined), tostring(view.has_igniter), tostring(view.igniter),
    tostring(view.lit), tostring(view.element), tostring(view.price), tostring(view.side), tostring(view.mode), tostring(view.reserve)}
  for _, d in ipairs(view.dimensions or {}) do
    parts[#parts + 1] = type(d) == "table" and d.element .. tostring(d.ready) .. tostring(d.can) or d
  end
  for _, entry in ipairs(view.sway or {}) do parts[#parts + 1] = (entry.on and "1" or "0") .. (entry.found and "1" or "0") end
  for _, part in ipairs(view.missing or {}) do parts[#parts + 1] = part[1] .. part[2] end
  return table.concat(parts, "|")
end

local function draw_live(parent, live, key) label(parent, live[key]).name = "ds-live-" .. key end

local function draw_opening(body, view, live)
  if not shared.beyond then
    heading(body, "next")
    label(body, {"ds-gate-window.price", terajoules(view.price)})
    draw_live(body, live, "wait")
    label(body, {"ds-gate-window.need-sc", view.need_sc}, nil, {"ds-gate-window.need-tip"})
    label(body, {"ds-gate-window.later"})
    return
  end
  heading(body, "next")
  label(body, {"ds-gate-window.price", terajoules(view.price)}, nil, {"ds-gate-window.price-tip"})
  draw_live(body, live, "wait")
  label(body, {"ds-gate-window.need", view.need_sc, view.need_nb}, nil, {"ds-gate-window.need-tip"})
  local row = body.add{type = "flow", direction = "horizontal"}
  for _, entry in ipairs(view.elements) do
    local prototype = "ds-" .. entry.key
    local choice = row.add{type = "sprite-button", sprite = "item/" .. prototype, style = "slot_button", enabled = not entry.open,
      tooltip = {entry.open and "ds-gate-window.element-open" or "ds-gate-window.element-tip", {"item-name." .. prototype}, {"item-name." .. gate.ores[entry.key]}},
      tags = {ds_gate = "choose", element = entry.key}}
    choice.toggled = entry.key == view.element
  end
  label(body, {"ds-gate-window.chosen", name_of(view.element)})
  if view.advice and view.advice ~= view.element then label(body, {"ds-gate-window.advice", {"item-name.ds-" .. view.advice}}) end

  label(body, {"ds-gate-window.sway", view.chosen, gate.most_sway}, nil, {"ds-gate-window.sway-tip"})
  local grid = body.add{type = "table", column_count = 7}
  for index, entry in ipairs(view.sway) do
    local push = gate.sway[index]
    local choice = grid.add{type = "button", caption = symbols[entry.key], enabled = entry.found,
      tooltip = {entry.found and "ds-gate-window.sway-element" or "ds-gate-window.sway-unknown", {"ds-element-name." .. entry.key}, modifiers.line(push.modifier), push.factor, percent(push.price)},
      tags = {ds_gate = "sway", element = entry.key}}
    choice.style.width = 48
    choice.toggled = entry.on
  end

  heading(body, "odds")
  local odds = body.add{type = "table", column_count = 4}
  for index = 1, math.max(#gate.good, #gate.bad) do
    for _, list in ipairs({gate.good, gate.bad}) do
      local entry = list[index]
      if entry and view.odds[entry.name] then
        label(odds, modifiers.line(entry.name)).style.maximal_width = 170
        label(odds, {"ds-gate-window.percent", percent(view.odds[entry.name])})
      else odds.add{type = "empty-widget"} odds.add{type = "empty-widget"} end
    end
  end

  body.add{type = "checkbox", state = view.igniter, caption = {"ds-gate-window.igniter", percent(gate.igniter_discount)},
    tooltip = {view.has_igniter and "ds-gate-window.igniter-there" or "ds-gate-window.igniter-missing"}, tags = {ds_gate = "igniter"}}
  button(body, "open", {"ds-gate-window.open", name_of(view.element)}, view.can, view.reason)
end

local function draw_gate(body, view, live)
  for _, key in ipairs({"bank", "feed", "leak", "level"}) do draw_live(body, live, key) end
  if view.broken then
    heading(body, "broken")
    for _, part in ipairs(gate.repair) do label(body, {"ds-gate-window.part", part[2], "[item=" .. part[1] .. "]", {"item-name." .. part[1]}}) end
    button(body, "repair", {"ds-gate-window.repair"}, #view.missing == 0, #view.missing > 0 and {"ds-gate-reason.parts"} or nil)
  end
  if view.lined then label(body, {"ds-gate-window.lined"})
  elseif shared.beyond then button(body, "line", {"ds-gate-window.line", percent(gate.leak), percent(gate.lined_leak)}, view.has_lining, not view.has_lining and {"ds-gate-reason.no-lining"} or nil) end
  if #view.dimensions > 0 then
    heading(body, "dimensions")
    for _, d in ipairs(view.dimensions) do
      label(body, name_of(d.element), "semibold_label")
      list_modifiers(body, d.names)
      if d.ready then
        draw_live(body, live, "crossing-" .. d.element)
        button(body, "leave", {"ds-gate-window.leave"}, d.can, not d.can and {"ds-gate-window.leave-wait"} or nil, {element = d.element})
      else label(body, {"ds-gate-window.forming"}) end
    end
  end
  if view.price then draw_opening(body, view, live) else label(body, {"ds-gate-window.all-open"}) end
end

local function draw_return(body, view, live)
  if not view.element then return end
  label(body, name_of(view.element), "semibold_label")
  list_modifiers(body, view.names)
  label(body, {"ds-gate-window.cut-off"})
  draw_live(body, live, "bank")
  label(body, {"ds-gate-window.return-cost", terajoules(view.cost)})
  draw_live(body, live, "chance")
  button(body, "return", {"ds-gate-window.return"}, true)
end

local function draw_port(body, view, live)
  if not view.side then label(body, {"ds-gate-status.port-idle", gate.port_range}) return end
  if not view.element then label(body, {"ds-gate-status.port-waiting"}) return end
  if view.side == "home" then
    local items, selected = {}, 1
    for index, element in ipairs(view.dimensions) do
      items[index] = name_of(element)
      if element == view.element then selected = index end
    end
    body.add{type = "drop-down", items = items, selected_index = selected, tags = {ds_gate = "port-dimension"}}
  else label(body, name_of(view.element)) end
  for _, mode in ipairs({"send", "receive"}) do
    body.add{type = "radiobutton", state = view.mode == mode, caption = {"ds-gate-window." .. view.side .. "-" .. mode}, tags = {ds_gate = "port-mode", mode = mode}}
  end
  if view.broken then label(body, {"ds-gate-status.port-broken"}) end
  draw_live(body, live, "bank")
  label(body, {"ds-gate-window.port-cost", string.format("%.0f", gate.port_energy / 1000), string.format("%.0f", gate.port_rate / 1000), terajoules(view.reserve)})
end

local drawers = {gate = draw_gate, ["return"] = draw_return, port = draw_port, waiting = function(body) label(body, {"ds-gate-window.waiting"}) end, idle = function(body) label(body, {"ds-gate-window.second"}) end}

function gui.close(player)
  storage.gate.panels[player.index] = nil
  local frame = player.gui.relative[PANEL]
  if frame then frame.destroy() end
end

function gui.open(player, entity)
  gui.close(player)
  local frame = player.gui.relative.add
  {
    type = "frame", name = PANEL, direction = "vertical", caption = {"entity-name." .. entity.name},
    anchor = {gui = defines.relative_gui_type.container_gui, position = defines.relative_gui_position.right, name = entity.name}
  }
  local body = frame.add{type = "scroll-pane", name = "body", direction = "vertical", horizontal_scroll_policy = "never"}
  body.style.maximal_height = 800
  storage.gate.panels[player.index] = {entity = entity}
  gui.refresh(player)
end

function gui.refresh(player)
  local panel = storage.gate.panels[player.index]
  if not panel then return end
  local frame = player.gui.relative[PANEL]
  if not (panel.entity.valid and frame) then gui.close(player) return end
  local view, body = gui.view(panel.entity), frame.body
  local live, mark = live_texts(view), signature(view)
  if mark ~= panel.signature then
    panel.signature = mark
    body.clear()
    drawers[view.kind](body, view, live)
  else
    for key, text in pairs(live) do
      local line = body["ds-live-" .. key]
      if line then line.caption = text end
    end
  end
end

function gui.refresh_all()
  for index in pairs(storage.gate.panels) do
    local player = game.get_player(index)
    if player and player.connected then gui.refresh(player) else storage.gate.panels[index] = nil end
  end
end

------------------------------------------------------------------ clicks
local actions =
{
  open = function(_, entity) return core.open(entity.force) end,
  repair = function(_, entity) return core.repair(entity.force) end,
  line = function(_, entity) return core.line(entity.force) end,
  choose = function(_, entity, tags) return core.choose(entity.force, tags.element) end,
  sway = function(_, entity, tags) return core.toggle_sway(entity.force, tags.element) end,
  igniter = function(_, entity, _, element) return core.use_igniter(entity.force, element.state) end,
  leave = function(player, entity, tags) return core.travel(player, entity.force, tags.element) end,
  ["return"] = function(player, entity) return core.travel(player, entity.force) end,
  ["port-mode"] = function(_, entity, tags) return cargo.configure(entity, nil, tags.mode) end,
  ["port-dimension"] = function(_, entity, _, element) return cargo.configure(entity, core.state(entity.force).order[element.selected_index]) end
}

function gui.on_action(event)
  local element = event.element
  if not (element and element.valid) then return end
  local tags = element.tags
  local action = tags.ds_gate and actions[tags.ds_gate]
  local player = game.get_player(event.player_index)
  local panel = action and storage.gate.panels[event.player_index]
  if not (panel and panel.entity.valid and player and player.force == panel.entity.force) then return end
  -- A click also comes for check boxes and lists, which have events of their own.
  if event.name == defines.events.on_gui_click and element.type ~= "button" and element.type ~= "sprite-button" then return end
  local ok, reason = action(player, panel.entity, tags, element)
  if not ok and reason then player.create_local_flying_text{text = reason, create_at_cursor = true} end
  -- Drawn again in any case, so that a radio button or box never shows what was not accepted.
  if storage.gate.panels[event.player_index] then
    storage.gate.panels[event.player_index].signature = nil
    gui.refresh(player)
  end
end

local windows = {["ds-gate"] = true, ["ds-return-gate"] = true, ["ds-cargo-port"] = true}
function gui.on_opened(event)
  local player = game.get_player(event.player_index)
  if event.entity and event.entity.valid and windows[event.entity.name] and player.force == event.entity.force then gui.open(player, event.entity) end
end
function gui.on_closed(event)
  if event.entity and event.entity.valid and windows[event.entity.name] or storage.gate.panels[event.player_index] then gui.close(game.get_player(event.player_index)) end
end

return gui
