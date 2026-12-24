-- Numbers of the gate and the dimensions behind it. Energy is in joules, power in watts.
return function(shared)
  local gate = {}
  shared.gate = gate

  gate.elements = {"niobium", "zirconium", "thorium", "plutonium"} -- the first unopened one is the advice
  gate.ores = {niobium = "ds-columbite", zirconium = "ds-zircon", thorium = "ds-thorite", plutonium = "ds-plutonium-ore"}
  gate.opening = {1.2e12, 4.8e12, 19.2e12, 76.8e12} -- by how many have been opened
  gate.crossing_share = 0.1                         -- of that dimension's price in the list above
  gate.leak = 0.10                                  -- of the charge, a minute
  gate.lined_leak = 0.07
  gate.igniter_discount = 0.15

  gate.interval = 30       -- ticks between two charges of the bank
  gate.feeder_range = 60   -- tiles between the centres of gate and feeder
  gate.feeders = {["ds-gate-feeder"] = {watts = 4.5e9, key = "sc"}, ["ds-niobium-gate-feeder"] = {watts = 18e9, key = "nb"}}
  shared.machine_tiers["ds-gate-feeder"] = shared.SC
  shared.machine_tiers["ds-niobium-gate-feeder"] = shared.NB

  gate.port_range = 20      -- tiles around the gate or the return gate
  gate.port_rate = 100000   -- grams a second through one port
  gate.port_energy = 20000  -- joules per gram: 20 MJ per kilogram
  gate.reach = 30           -- how close a traveller has to stand

  gate.repair = {{"ds-platinum", 100}, {"superconductor", 200}, {"ds-titanium", 200}}

  -- The arrival place
  gate.ground_radius = 60
  gate.ore_centre = {40, 0}
  gate.ore_radius = 16
  gate.ore_amount = 5000000
  gate.chunks = 3           -- made in every direction before the gate lets anyone through

  -- Of enemies: 0 is a fresh world, 1 the worst. A dimension does not depend on how far Nauvis has come.
  gate.evolution = 0.5

  -- What a dimension can roll. `opposite` never comes with it. `text` is what the locale line gets as __1__.
  gate.good =
  {
    {name = "rich-ore", opposite = "poor-ore", ore = 2, text = "100"},
    {name = "rich-element", element = 2, text = "100"},
    {name = "strong-sun", opposite = "weak-sun", solar = 2, text = "100"},
    {name = "long-days", opposite = "long-nights", day = {dusk = 0.40, evening = 0.47, morning = 0.53, dawn = 0.60}},
    {name = "few-enemies", opposite = "many-enemies", nests = {0.5, 0.6}, enemies = true},
    {name = "fast-machines", opposite = "slow-machines", effect = {speed = 0.25}, text = "25"},
    {name = "thrifty-machines", opposite = "hungry-machines", effect = {consumption = -0.3}, text = "30"},
    {name = "productivity", effect = {productivity = 0.15}, text = "15"}
  }
  gate.bad =
  {
    {name = "poor-ore", opposite = "rich-ore", ore = 0.5, text = "50"},
    {name = "weak-sun", opposite = "strong-sun", solar = 0.5, text = "50"},
    {name = "long-nights", opposite = "long-days", day = {dusk = 0.10, evening = 0.20, morning = 0.80, dawn = 0.90}},
    {name = "strong-enemies", evolution = 0.95, enemies = true, text = "95"},
    {name = "many-enemies", opposite = "few-enemies", nests = {2, 1.5}, enemies = true},
    {name = "slow-machines", opposite = "fast-machines", effect = {speed = -0.2}, text = "20"},
    {name = "hungry-machines", opposite = "thrifty-machines", effect = {consumption = 0.4}, text = "40"},
    {name = "pollution", effect = {pollution = 1}, text = "100"}
  }
  gate.good_count, gate.bad_count = 3, 2
  gate.modifiers = {}
  for _, entry in pairs(gate.good) do gate.modifiers[entry.name] = entry end
  for _, entry in pairs(gate.bad) do gate.modifiers[entry.name] = entry end

  -- Elements that exist in name only. Each makes one good modifier `factor` times as likely and the opening dearer by `price`.
  gate.most_sway = 3
  gate.sway = {}
  local function sway(factor, price, list)
    for _, pair in ipairs(list) do gate.sway[#gate.sway + 1] = {key = pair[1], modifier = pair[2], factor = factor, price = price} end
  end
  sway(2, 0.1, {{"astatine", "strong-sun"}, {"francium", "long-days"}, {"fermium", "rich-ore"}, {"mendelevium", "rich-element"}, {"nobelium", "few-enemies"},
    {"lawrencium", "fast-machines"}, {"rutherfordium", "thrifty-machines"}, {"dubnium", "productivity"}, {"seaborgium", "rich-element"}, {"bohrium", "rich-ore"}})
  sway(3, 0.2, {{"hassium", "rich-ore"}, {"meitnerium", "strong-sun"}, {"darmstadtium", "long-days"}, {"roentgenium", "few-enemies"}, {"copernicium", "thrifty-machines"},
    {"nihonium", "fast-machines"}, {"flerovium", "rich-element"}, {"moscovium", "rich-ore"}, {"livermorium", "thrifty-machines"}, {"tennessine", "fast-machines"}, {"oganesson", "productivity"}})
  gate.sway_by_key = {}
  for _, entry in pairs(gate.sway) do gate.sway_by_key[entry.key] = entry end
end
