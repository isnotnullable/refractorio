-- Runs last: a chemical plant of a higher tier makes everything the vanilla one makes, whatever other parts or mods added.
local original = data.raw["assembling-machine"]["chemical-plant"]
for tier = 2, 3 do
  data.raw["assembling-machine"]["ds-chemical-plant-" .. tier].crafting_categories = table.deepcopy(original.crafting_categories)
end
