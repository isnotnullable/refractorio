local u = {}

u.icons = "__refractorio__/graphics/icons/"

-- Tint every visible sprite layer of a copied vanilla graphic.
function u.tint(node, tint)
  if type(node) ~= "table" then return end
  if (node.filename or node.filenames or node.stripes) and not (node.draw_as_shadow or node.draw_as_light or node.draw_as_glow) then
    node.tint = tint
  end
  for _, child in pairs(node) do u.tint(child, tint) end
end

-- Copy a vanilla entity together with the item that places it.
function u.copy_entity(kind, source, name, tint, graphics_keys)
  local entity = table.deepcopy(data.raw[kind][source])
  entity.name = name
  entity.icons = {{icon = entity.icon, tint = tint}}
  entity.icon = nil
  entity.minable.result = name
  entity.next_upgrade = nil
  entity.fast_replaceable_group = nil
  entity.factoriopedia_simulation = nil
  for _, key in pairs(graphics_keys or {}) do u.tint(entity[key], tint) end
  return entity
end

function u.copy_item(source, name, tint, fields)
  local item = table.deepcopy(data.raw.item[source] or data.raw["item-with-entity-data"][source])
  item.name = name
  item.icons = {{icon = item.icon, tint = tint}}
  item.icon = nil
  item.pictures = nil
  item.place_result = name
  for key, value in pairs(fields or {}) do item[key] = value end
  return item
end

return u
