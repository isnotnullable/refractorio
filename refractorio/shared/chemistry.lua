-- Values of the element chemistry used by prototypes and scripts.
return function(shared)
  local machine_tiers = shared.machine_tiers
  machine_tiers["ds-bronze-crusher"] = shared.LV
  machine_tiers["ds-air-separator"] = shared.MV
  machine_tiers["ds-irradiation-chamber"] = shared.HV
  shared.pole_tiers["ds-galvanised-pole"] = shared.MV

  -- Every radioactive item. Decay does not care about temperature.
  for _, material in pairs(require("materials")) do
    if material.minutes then shared.never_cooled[material.name] = true end
  end

  -- What ten of a mix give, in item and chance. A fluid mix takes `amount` instead.
  shared.splits =
  {
    ["ds-iron-slag"] = {{"ds-manganese", 3}, {"ds-vanadium", 2}},
    ["ds-anode-slime"] = {{"ds-gold", 3}, {"ds-selenium", 2}, {"ds-molybdenum", 2}, {"ds-arsenic", 2}, {"ds-tellurium", 1}, {"ds-rhenium", 1, 0.25}},
    ["ds-flue-dust"] = {{"ds-barium", 3}, {"ds-antimony", 3}, {"ds-cadmium", 2}, {"ds-bismuth", 2}, {"ds-indium", 1}, {"ds-germanium", 1}, {"ds-mercury", 1}, {"ds-thallium", 1}},
    ["ds-granite-concentrate"] = {{"ds-beryllium", 2}, {"ds-rubidium", 2}, {"ds-caesium", 1}},
    ["ds-platinum-group-metals"] = {{"ds-platinum", 3}, {"ds-palladium", 2}, {"ds-ruthenium", 2}, {"ds-rhodium", 1}, {"ds-iridium", 1}, {"ds-osmium", 1}},
    ["ds-light-rare-earths"] = {{"ds-neodymium", 3}, {"ds-cerium", 3}, {"ds-lanthanum", 2}, {"ds-praseodymium", 1}, {"ds-samarium", 1}, {"ds-europium", 1, 0.25}},
    ["ds-heavy-rare-earths"] = {{"ds-yttrium", 3}, {"ds-gadolinium", 2}, {"ds-dysprosium", 2}, {"ds-erbium", 2}, {"ds-terbium", 1}, {"ds-ytterbium", 1}, {"ds-lutetium", 1}, {"ds-thulium", 1, 0.25}},
    ["ds-uranium-tailings"] = {{"ds-radium", 2}, {"ds-actinium", 1}},
    ["ds-fission-products"] = {{"ds-technetium", 3}, {"ds-promethium-147", 1}},
    ["ds-minor-actinides"] = {{"ds-neptunium", 3}, {"ds-americium", 2}, {"ds-curium", 2}},
    ["ds-irradiated-curium"] = {{"ds-berkelium", 1}, {"ds-californium", 1}, {"ds-einsteinium", 1, 0.25}},
    ["ds-bittern"] = {amount = 100, {"ds-bromine", 3}, {"ds-potassium", 3}, {"ds-strontium", 2}, {"ds-boron", 2}, {"ds-iodine", 1}},
    ["ds-rare-gas"] = {amount = 20, {"ds-neon", 6}, {"ds-krypton", 4}, {"ds-xenon", 2}}
  }

  -- Chance that a run uses up its catalyst
  shared.catalyst_wear = 0.01

  -- Rare elements that turn up by chance. One centrifuging of ore in a thousand gives one of the first list, one in ten thousand
  -- one of the second. The centrifuge has no pipes, so gases come in a barrel.
  shared.trace_chance, shared.rare_trace_chance = 0.001, 0.0001
  shared.traces = {"ds-magnesium", "ds-phosphorus", "ds-calcium", "ds-titanium", "ds-chromium", "ds-cobalt", "ds-nickel", "ds-neodymium", "ds-platinum",
    "lithium", "holmium-plate", "tungsten-plate", "ds-helium-barrel", "ds-nitrogen-barrel", "fluorine-barrel"}
  shared.rare_traces = {"ds-niobium", "ds-zirconium", "ds-thorium", "ds-plutonium"}
end
