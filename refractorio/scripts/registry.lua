-- Flat lists of tracked entities that can be walked a slice at a time.
local registry = {}

function registry.new() return {list = {}, index = {}, cursor = 1} end

function registry.add(set, unit, record)
  if set.index[unit] then return end
  set.list[#set.list + 1] = {unit = unit, data = record}
  set.index[unit] = #set.list
end

function registry.get(set, unit)
  local position = set.index[unit]
  return position and set.list[position].data
end

function registry.remove(set, unit)
  local position = set.index[unit]
  if not position then return nil end
  local record = set.list[position].data
  local last = set.list[#set.list]
  set.list[position] = last
  set.index[last.unit] = position
  set.list[#set.list] = nil
  set.index[unit] = nil
  return record
end

-- Visit up to `count` records. Returns true when the walk reached the end of the list.
function registry.walk(set, count, visit)
  for _ = 1, count do
    local entry = set.list[set.cursor]
    if not entry then set.cursor = 1 return true end
    visit(entry.unit, entry.data)
    -- A visit may remove its own record; the swapped-in record then takes this position.
    if set.list[set.cursor] == entry then set.cursor = set.cursor + 1 end
  end
  if set.list[set.cursor] == nil then set.cursor = 1 return true end
  return false
end

return registry
