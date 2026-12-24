-- Sampling by hand, prospector radars, survey terminals and spidertron exploration.
local shared = require("shared")
local deposits = require("scripts.deposits")
local prospecting = {}
local SAMPLE_REACH = require("shared").sample_reach
local DEPOSIT_SPACING = 96
local EXPLORE_RADIUS = 40 -- chunks
local EXPLORE_TIMEOUT = 60 * 60
local RADARS, TERMINAL = shared.prospector_radars, "ds-survey-terminal"

function prospecting.init()
  storage.survey = storage.survey or {}
  storage.terminals = storage.terminals or {}
  storage.radars = storage.radars or {}
  storage.explorers = storage.explorers or {}
  deposits.init()
end

local function survey_of(surface, force)
  local key = surface.index .. "/" .. force.index
  local survey = storage.survey[key]
  if not survey then
    survey = {chunks = {}, totals = {}, deposits = {}}
    storage.survey[key] = survey
  end
  return survey
end
prospecting.survey_of = survey_of

local function resource_icon(name) return "[entity=" .. name .. "]" end

------------------------------------------------------------------ hand samples
function prospecting.sample(kit, origin, entities)
  local reach, amounts, total, too_far = SAMPLE_REACH[kit], {}, 0, false
  for _, resource in pairs(entities) do
    if resource.type == "resource" then
      local dx, dy = resource.position.x - origin.x, resource.position.y - origin.y
      if dx * dx + dy * dy <= reach * reach then
        amounts[resource.name] = (amounts[resource.name] or 0) + resource.amount
        total = total + resource.amount
      else
        too_far = true
      end
    end
  end
  if total == 0 then return too_far and {"ds-message.sample-too-far", reach} or {"ds-message.sample-empty"} end
  local parts = {}
  for name, amount in pairs(amounts) do
    parts[#parts + 1] = resource_icon(name) .. " " .. string.format("%.0f%%", 100 * amount / total) .. " (" .. string.format("%.1fk", amount / 1000) .. ")"
  end
  return {"ds-message.sample", table.concat(parts, "  ")}
end

function prospecting.on_selected(event)
  if not SAMPLE_REACH[event.item] then return end
  local player = game.get_player(event.player_index)
  local character = player.character
  if not character or character.surface ~= event.surface then player.print({"ds-message.sample-no-body"}) return end
  player.print(prospecting.sample(event.item, character.position, event.entities))
end

------------------------------------------------------------------ surveying
function prospecting.survey_chunk(surface, force, cx, cy)
  local survey = survey_of(surface, force)
  local key = cx .. ":" .. cy
  -- Repeat visits only apply the difference, so mined ore disappears from the totals.
  local before = survey.chunks[key] or {}
  local amounts, centres = {}, {}
  for _, resource in pairs(surface.find_entities_filtered{type = "resource", area = {{cx * 32, cy * 32}, {cx * 32 + 32, cy * 32 + 32}}}) do
    amounts[resource.name] = (amounts[resource.name] or 0) + resource.amount
    centres[resource.name] = centres[resource.name] or resource.position
  end
  survey.chunks[key] = amounts
  for name in pairs(before) do amounts[name] = amounts[name] or 0 end
  for name, now in pairs(amounts) do
    local amount = now - (before[name] or 0)
    survey.totals[name] = (survey.totals[name] or 0) + amount
    local position, known = centres[name] or {x = cx * 32 + 16, y = cy * 32 + 16}, nil
    for _, deposit in pairs(survey.deposits) do
      if deposit.name == name and math.abs(deposit.x - position.x) < DEPOSIT_SPACING and math.abs(deposit.y - position.y) < DEPOSIT_SPACING then known = deposit break end
    end
    if known then
      known.amount = math.max(0, known.amount + amount)
    elseif now > 0 then
      known = {name = name, x = math.floor(position.x), y = math.floor(position.y), amount = amount}
      survey.deposits[#survey.deposits + 1] = known
    end
    if not known then goto next_resource end
    local text = string.format("%.0fk", known.amount / 1000)
    if known.tag and known.tag.valid then known.tag.text = text
    elseif not known.tagged then known.tagged = true known.tag = force.add_chart_tag(surface, {position = {known.x, known.y}, text = text, icon = {type = "entity", name = name}}) end
    ::next_resource::
  end
end

-- What a radar or spidertron does to a chunk: count its ore and look underneath.
function prospecting.survey_deep(surface, force, cx, cy)
  prospecting.survey_chunk(surface, force, cx, cy)
  deposits.on_surveyed(surface, force, cx, cy)
end

function prospecting.on_sector_scanned(event)
  local radar = event.radar
  if not RADARS[radar.name] then return end
  local surface, force = radar.surface, radar.force
  prospecting.survey_deep(surface, force, event.chunk_position.x, event.chunk_position.y)
  -- The chunks the radar always sees are never scanned as sectors, so they are taken one at a time.
  local chunks = survey_of(surface, force).chunks
  local home_x, home_y, near = math.floor(radar.position.x / 32), math.floor(radar.position.y / 32), radar.prototype.get_max_distance_of_nearby_sector_revealed(radar.quality)
  for cx = home_x - near, home_x + near do for cy = home_y - near, home_y + near do
    if not chunks[cx .. ":" .. cy] and surface.is_chunk_generated({cx, cy}) then prospecting.survey_deep(surface, force, cx, cy) return end
  end end
end

function prospecting.place_deposits() deposits.place_pending(prospecting.survey_chunk) end

------------------------------------------------------------------ terminals
local function radar_running(surface, force)
  for _, radar in pairs(storage.radars) do
    if radar.valid and radar.surface == surface and radar.force == force and radar.energy > 0 and not radar.disabled_by_script then return true end
  end
  return false
end

function prospecting.update_terminals()
  for unit, terminal in pairs(storage.terminals) do
    if not terminal.valid then
      storage.terminals[unit] = nil
    else
      local filters = {}
      if radar_running(terminal.surface, terminal.force) then
        local survey = survey_of(terminal.surface, terminal.force)
        for name, amount in pairs(survey.totals) do
          filters[#filters + 1] = {value = {type = "entity", name = name, quality = "normal"}, min = math.min(2000000000, math.floor(amount / 1000))}
        end
        local latest = survey.deposits[#survey.deposits]
        if latest then
          filters[#filters + 1] = {value = {type = "virtual", name = "signal-X", quality = "normal"}, min = latest.x}
          filters[#filters + 1] = {value = {type = "virtual", name = "signal-Y", quality = "normal"}, min = latest.y}
        end
      end
      local behavior = terminal.get_or_create_control_behavior()
      local section = behavior.get_section(1) or behavior.add_section()
      if section then section.filters = filters end
    end
  end
end

------------------------------------------------------------------ spidertron exploration
local function dangerous(surface, force, position)
  return #surface.find_entities_filtered{type = {"unit-spawner", "turret"}, position = position, radius = 56, limit = 1, force = "enemy"} > 0
end

local function next_chunk(explorer)
  local survey = survey_of(explorer.spider.surface, explorer.spider.force)
  local best, best_distance
  local here = explorer.spider.position
  -- Every third chunk: one stop surveys the ring of chunks around it.
  for ring = 1, math.floor(EXPLORE_RADIUS / 3) do
    for i = -ring, ring do
      for j = -ring, ring do
        if math.max(math.abs(i), math.abs(j)) == ring then
          local cx, cy = explorer.home_x + i * 3, explorer.home_y + j * 3
          local key = cx .. ":" .. cy
          if not survey.chunks[key] and not explorer.skipped[key] then
            local dx, dy = cx * 32 + 16 - here.x, cy * 32 + 16 - here.y
            local distance = dx * dx + dy * dy
            if not best or distance < best_distance then best, best_distance = {cx, cy, key}, distance end
          end
        end
      end
    end
    if best then return best end
  end
end

local function stop_exploring(unit, message)
  local explorer = storage.explorers[unit]
  storage.explorers[unit] = nil
  if not explorer.spider.valid then return end
  explorer.spider.autopilot_destination = explorer.home
  explorer.spider.force.print({message, explorer.spider.gps_tag})
end

local function send_onwards(unit, explorer)
  local spider = explorer.spider
  if spider.get_health_ratio() < 0.5 then stop_exploring(unit, "ds-message.explore-damaged") return end
  for _ = 1, 20 do
    local target = next_chunk(explorer)
    if not target then stop_exploring(unit, "ds-message.explore-done") return end
    local position = {x = target[1] * 32 + 16, y = target[2] * 32 + 16}
    if not dangerous(spider.surface, spider.force, position) then
      explorer.target, explorer.deadline = target, game.tick + EXPLORE_TIMEOUT
      spider.surface.request_to_generate_chunks(position, 2)
      spider.autopilot_destination = position
      return
    end
    explorer.skipped[target[3]] = true
  end
  explorer.target, explorer.deadline = nil, game.tick + 60 -- carry on searching shortly
end

-- `notify` is anything with a print method: a player or a force.
function prospecting.toggle_explore(notify, spider)
  local unit = spider.unit_number
  if storage.explorers[unit] then stop_exploring(unit, "ds-message.explore-stopped") return end
  if not spider.force.technologies["ds-autonomous-survey"].researched then notify.print({"ds-message.explore-research"}) return end
  local radar = nil
  for _, candidate in pairs(storage.radars) do
    if candidate.valid and candidate.surface == spider.surface and candidate.force == spider.force then radar = candidate break end
  end
  if not radar then notify.print({"ds-message.explore-radar"}) return end
  local explorer =
  {
    spider = spider, skipped = {}, home = {x = radar.position.x + 4, y = radar.position.y},
    home_x = math.floor(radar.position.x / 32), home_y = math.floor(radar.position.y / 32)
  }
  storage.explorers[unit] = explorer
  notify.print({"ds-message.explore-started"})
  send_onwards(unit, explorer)
end

function prospecting.on_hotkey(event)
  local player = game.get_player(event.player_index)
  local spider = player.selected
  if not (spider and spider.type == "spider-vehicle") then spider = player.vehicle end
  if spider and spider.type == "spider-vehicle" and spider.force == player.force then prospecting.toggle_explore(player, spider)
  else player.print({"ds-message.explore-select"}) end
end

function prospecting.on_arrived(event)
  local explorer = storage.explorers[event.vehicle.unit_number]
  if not (explorer and explorer.target) then return end
  local cx, cy = explorer.target[1], explorer.target[2]
  for dx = -1, 1 do for dy = -1, 1 do
    if explorer.spider.surface.is_chunk_generated({cx + dx, cy + dy}) then
      prospecting.survey_deep(explorer.spider.surface, explorer.spider.force, cx + dx, cy + dy)
    end
  end end
  explorer.skipped[explorer.target[3]] = true
  send_onwards(event.vehicle.unit_number, explorer)
end

function prospecting.check_explorers()
  for unit, explorer in pairs(storage.explorers) do
    if not explorer.spider.valid then
      storage.explorers[unit] = nil
    elseif game.tick > explorer.deadline then
      -- Blocked by a lake or a cliff line: give up on this spot and move on.
      if explorer.target then explorer.skipped[explorer.target[3]] = true end
      send_onwards(unit, explorer)
    end
  end
end

------------------------------------------------------------------ registration
function prospecting.on_built(entity)
  if RADARS[entity.name] then storage.radars[entity.unit_number] = entity return true end
  if entity.name == TERMINAL then storage.terminals[entity.unit_number] = entity return true end
  return false
end

function prospecting.on_removed(unit)
  storage.radars[unit] = nil
  storage.terminals[unit] = nil
end

function prospecting.names()
  local names = {TERMINAL}
  for name in pairs(RADARS) do names[#names + 1] = name end
  return names
end

return prospecting
