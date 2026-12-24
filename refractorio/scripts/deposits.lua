-- Deep deposits. Nothing marks them on the map; the ore appears once its spot has been surveyed.
local shared = require("shared")
local deposits = {}
local deep = shared.deep
local TRIES = 6

function deposits.init()
  storage.deposits = storage.deposits or {cells = {}, pending = {}, with_uraninite = true}
  -- Saves from before deep uranium: what was rolled but never found is rolled again, with uranium among it. Found deposits stay.
  if not storage.deposits.with_uraninite then
    storage.deposits.with_uraninite = true
    for key, cell in pairs(storage.deposits.cells) do if not cell.found then storage.deposits.cells[key] = nil end end
  end
end

local function random_centre(random, cx, cy)
  -- Kept one chunk inside the cell so that neighbouring deposits do not touch.
  local span = (deep.cell - 2) * 32
  return {x = (cx * deep.cell + 1) * 32 + random(0, span - 1), y = (cy * deep.cell + 1) * 32 + random(0, span - 1)}
end

local function too_close(centre) return centre.x ^ 2 + centre.y ^ 2 < deep.clear_radius ^ 2 end

-- The same map seed always gives the same deposits, whatever order they are surveyed in.
local function make_cell(surface, cx, cy)
  local seed = (surface.map_gen_settings.seed + cx * 73856093 + cy * 19349663) % 4294967296
  local random = game.create_random_generator(math.max(341, seed))
  for _ = 1, 3 do random() end
  local total = 0
  for _, entry in pairs(deep.weights) do total = total + entry[2] end
  local roll, mineral = random() * total, deep.weights[1]
  for _, entry in pairs(deep.weights) do
    roll = roll - entry[2]
    if roll <= 0 then mineral = entry break end
  end
  -- The map generator's sliders for this mineral apply here too.
  local control = surface.map_gen_settings.autoplace_controls[mineral.ore or "ds-" .. mineral[1]] or {richness = 1, size = 1, frequency = 1}
  if control.size == 0 then return {empty = true} end
  local cell =
  {
    mineral = mineral[1], traced = mineral.traced, richness = (0.6 + random()) * control.richness * (mineral.share or 1), centres = {}, try = 1, seed = random(341, 2147483647),
    radius = (deep.radius[1] + random() * (deep.radius[2] - deep.radius[1])) * math.min(1.6, math.sqrt(control.size))
  }
  for index = 1, TRIES do
    local centre = random_centre(random, cx, cy)
    while too_close(centre) do centre = random_centre(random, cx, cy) end
    cell.centres[index] = centre
  end
  return cell
end

function deposits.cell_at(surface, chunk_x, chunk_y)
  if not (surface.planet and surface.planet.name == "nauvis") then return nil end
  local cx, cy = math.floor(chunk_x / deep.cell), math.floor(chunk_y / deep.cell)
  local key = surface.index .. "/" .. cx .. ":" .. cy
  local cells = storage.deposits.cells
  if not cells[key] then cells[key] = make_cell(surface, cx, cy) end
  return cells[key], key
end

-- Called for every surveyed chunk. What only a tracer finds is not reported.
function deposits.on_surveyed(surface, force, chunk_x, chunk_y)
  local cell, key = deposits.cell_at(surface, chunk_x, chunk_y)
  if not cell or cell.empty or cell.found or cell.traced then return end
  local centre = cell.centres[cell.try]
  if math.floor(centre.x / 32) ~= chunk_x or math.floor(centre.y / 32) ~= chunk_y then return end
  cell.found = true
  storage.deposits.pending[key] = {surface = surface, force = force}
  surface.request_to_generate_chunks(centre, 2)
end

local function cells_near(surface, position, reach, visit)
  local size = deep.cell * 32
  for cx = math.floor((position.x - reach) / size), math.floor((position.x + reach) / size) do
    for cy = math.floor((position.y - reach) / size), math.floor((position.y + reach) / size) do
      visit(deposits.cell_at(surface, cx * deep.cell, cy * deep.cell))
    end
  end
end

-- A tracer let go at `position`: how many new deposits it shows, or nothing where there are none to look for.
function deposits.trace(surface, force, position, reach)
  if not (surface.planet and surface.planet.name == "nauvis") then return nil end
  local count = 0
  cells_near(surface, position, reach, function(cell, key)
    if not cell.traced or cell.found or cell.empty then return end
    local centre = cell.centres[cell.try]
    if (centre.x - position.x) ^ 2 + (centre.y - position.y) ^ 2 > reach * reach then return end
    cell.found, count = true, count + 1
    storage.deposits.pending[key] = {surface = surface, force = force}
    surface.request_to_generate_chunks(centre, 2)
  end)
  return count
end

-- For tests: every deposit around a point, found or not.
function deposits.peek(surface, position, reach)
  local list = {}
  cells_near(surface, position, reach, function(cell)
    if not cell.empty then list[#list + 1] = {mineral = cell.mineral, centre = cell.centres[cell.try], found = cell.found or false} end
  end)
  return list
end

local function ready(surface, centre)
  local cx, cy = math.floor(centre.x / 32), math.floor(centre.y / 32)
  for dx = -1, 1 do for dy = -1, 1 do
    if not surface.is_chunk_generated({cx + dx, cy + dy}) then return false end
  end end
  return true
end

local function place(surface, cell, centre)
  local name, spots, wanted = "ds-deep-" .. cell.mineral, {}, 0
  local random = game.create_random_generator(cell.seed)
  local phase, reach = random() * 6.28, math.ceil(cell.radius * 1.25)
  for x = -reach, reach do for y = -reach, reach do
    -- A slightly wavy outline, richest in the middle.
    local edge = cell.radius * (1 + 0.15 * math.sin(3 * math.atan2(y, x) + phase))
    local depth = 1 - math.sqrt(x * x + y * y) / edge
    if depth > 0 then
      wanted = wanted + 1
      local position = {x = centre.x + x + 0.5, y = centre.y + y + 0.5}
      if surface.can_place_entity{name = name, position = position} then spots[#spots + 1] = {position, 0.3 + depth} end
    end
  end end
  -- Mostly under a lake or another patch: no deposit here.
  if #spots < wanted * 0.6 then return 0 end
  local share = 0
  for _, spot in pairs(spots) do share = share + spot[2] end
  local distance = math.sqrt(centre.x ^ 2 + centre.y ^ 2)
  local total = deep.amount * cell.richness * (1 + math.max(0, distance - deep.clear_radius) / 1500)
  for _, spot in pairs(spots) do
    surface.create_entity{name = name, position = spot[1], amount = math.max(1, math.floor(total * spot[2] / share)), enable_tree_removal = false, snap_to_tile_center = true}
  end
  return total
end

-- `survey_chunk` books the new ore into the survey, which tags it on the map.
function deposits.place_pending(survey_chunk)
  for key, job in pairs(storage.deposits.pending) do
    local cell = storage.deposits.cells[key]
    if not (job.surface.valid and job.force.valid) then
      storage.deposits.pending[key] = nil
    elseif ready(job.surface, cell.centres[cell.try]) then
      local centre = cell.centres[cell.try]
      local total = place(job.surface, cell, centre)
      if total > 0 then
        storage.deposits.pending[key] = nil
        local cx, cy = math.floor(centre.x / 32), math.floor(centre.y / 32)
        for dx = -1, 1 do for dy = -1, 1 do survey_chunk(job.surface, job.force, cx + dx, cy + dy) end end
        job.force.chart(job.surface, {{centre.x - 32, centre.y - 32}, {centre.x + 32, centre.y + 32}})
        job.force.print({"ds-message.deep-found", "[entity=ds-deep-" .. cell.mineral .. "]", string.format("%.1f", total / 1000000),
          "[gps=" .. math.floor(centre.x) .. "," .. math.floor(centre.y) .. "," .. job.surface.name .. "]"})
      elseif cell.try < TRIES then
        cell.try = cell.try + 1
        job.surface.request_to_generate_chunks(cell.centres[cell.try], 2)
      else
        cell.empty = true
        storage.deposits.pending[key] = nil
      end
    end
  end
end

-- Every deposit placed so far.
function deposits.list()
  local list = {}
  for key, cell in pairs(storage.deposits.cells) do
    if cell.found and not cell.empty and not storage.deposits.pending[key] then
      list[#list + 1] = {x = cell.centres[cell.try].x, y = cell.centres[cell.try].y, mineral = cell.mineral}
    end
  end
  return list
end

return deposits
