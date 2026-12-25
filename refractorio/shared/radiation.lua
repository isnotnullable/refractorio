-- What radiates, how far, and what keeps it out.
return function(shared)
  local radiation =
  {
    reach = 8,       -- tiles from the edge of what holds the items
    background = 1,  -- damage a second that a body mends by itself; taken off after armour
    grace = 7200,    -- ticks without harm after an update that brings radiation into a running game
    limit = 20,      -- damage a second, however much there is
    -- Strength of one item at arm's length, by how fast it decays
    levels = {strong = 1, medium = 0.6, weak = 0.3, faint = 0.1},
    items = {},
    -- Share of the damage that armour takes away
    armour = {["light-armor"] = 0.1, ["heavy-armor"] = 0.2, ["modular-armor"] = 0.35, ["power-armor"] = 0.5, ["power-armor-mk2"] = 0.7, ["mech-armor"] = 0.8},
    -- Nothing gets out of these.
    sealed = {["ds-lead-chest"] = true, ["ds-irradiation-chamber"] = true},
    -- Nothing gets into the cabin of these.
    cabins = {["tank"] = true, ["spidertron"] = true}
  }
  for _, material in pairs(require("materials")) do
    local minutes = material.minutes
    if minutes then radiation.items[material.name] = minutes <= 20 and "strong" or minutes <= 60 and "medium" or "weak" end
  end
  radiation.items["ds-radon-tracer"] = "strong"
  radiation.items["ds-promethium-147"] = "medium"
  -- These last for ages, so little of them decays at any moment. Uranium and thorium are weaker still and harm nobody.
  for _, name in pairs({"ds-technetium", "ds-neptunium", "ds-plutonium", "ds-uranium-233", "ds-uranium-tailings", "ds-fission-products", "ds-minor-actinides", "ds-irradiated-curium",
    "depleted-uranium-fuel-cell", "ds-depleted-thorium-fuel-cell"}) do radiation.items[name] = "faint" end
  shared.radiation = radiation
end
