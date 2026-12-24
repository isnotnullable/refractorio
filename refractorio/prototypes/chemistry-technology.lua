-- Technologies of the element chemistry. The four metals of the dimensions are in gate.lua.
local u = require("prototypes.util")
local shared = require("shared")
local tech = u.tech
local base = "__base__/graphics/technology/"
local space = "__space-age__/graphics/technology/"

local function splits(...)
  local names = {}
  for _, mix in pairs({...}) do
    for _, part in ipairs(shared.splits["ds-" .. mix]) do names[#names + 1] = "ds-split-" .. part[1]:sub(4) .. "-from-" .. mix end
  end
  return names
end
local function with(names, ...)
  local all = {...}
  for _, name in pairs(names) do all[#all + 1] = name end
  return all
end

tech("ds-tin-and-zinc", base .. "steel-processing.png", {1, 0.85, 0.65}, 100, 30, "al", {"ds-ore-washing", "steel-processing"},
  {"ds-crush-cassiterite", "ds-wash-cassiterite", "ds-smelt-raw-cassiterite", "ds-smelt-crushed-cassiterite", "ds-tin-plate", "ds-zinc", "ds-bronze-bearing", "ds-bronze-crusher",
   "ds-galvanised-pole", "ds-galvanised-pipe-to-ground"})
u.unlock("advanced-circuit", "ds-tin-advanced-circuit")
u.unlock("military-2", "ds-brass-magazine")
for _, pair in pairs({{"advanced-circuit", "ds-tin-and-zinc"}, {"ds-ore-centrifuging", "ds-tin-and-zinc"}}) do table.insert(data.raw.technology[pair[1]].prerequisites, pair[2]) end
u.unlock("ds-ore-centrifuging", "ds-centrifuge-cassiterite")

tech("ds-mix-separation", base .. "uranium-processing.png", {0.8, 0.9, 1}, 250, 30, "alc", {"ds-ore-centrifuging", "ds-electrolysis"},
  with(splits("iron-slag", "anode-slime", "flue-dust", "granite-concentrate"), "ds-manganese-steel", "ds-molybdenum-lubricant", "ds-gold-by-mercury"))
tech("ds-trace-recovery", base .. "uranium-processing.png", {0.7, 0.7, 0.7}, 200, 30, "alcs", {"ds-mix-separation", "space-science-pack"},
  (function() local names = {} for _, list in pairs({shared.traces, shared.rare_traces}) do for _, name in ipairs(list) do names[#names + 1] = "ds-trace-" .. name:gsub("^ds%-", "") end end return names end)())
tech("ds-brine-chemistry", base .. "oil-gathering.png", {0.6, 1, 0.9}, 200, 30, "alc", {"ds-electrolysis", "plastics", "explosives", "electric-energy-accumulators"},
  with(splits("bittern"), "ds-salt", "ds-sodium", "ds-gas-vent", "ds-chlorine-plastic", "ds-sodium-aluminium", "ds-potassium-explosives", "ds-sodium-accumulator", "ds-zinc-by-strontium"))
tech("ds-gas-separation", base .. "advanced-oil-processing.png", {0.75, 0.88, 1}, 200, 30, "alc", {"ds-electrolysis", "advanced-material-processing-2"},
  with(splits("rare-gas"), "ds-air-separator", "ds-gas-vent", "ds-air-nauvis", "ds-air-gleba", "ds-water-electrolysis", "ds-hydrogen-iron", "ds-oxygen-steel"))
u.unlock("processing-unit", "ds-silicon-processing-unit")
tech("ds-silicon-refining", "ds-silicon", nil, 250, 30, "alc", {"ds-brine-chemistry", "ds-gas-separation", "processing-unit"},
  {"ds-stone-silicon", "ds-chlorine-silicon", "ds-neon-processing-unit"})
tech("ds-refractory-metals", "ds-titanium", nil, 400, 60, "alcsm", {"metallurgic-science-pack", "ds-brine-chemistry"},
  {"ds-crush-mineral-sand", "ds-crush-chromite", "ds-titanium", "ds-titanium-from-calcium", "ds-chromium", "ds-calcium", "ds-clean-slag", "ds-calcium-concrete"})
tech("ds-rare-earths", "ds-neodymium", nil, 400, 60, "alcse", {"electromagnetic-science-pack", "ds-mix-separation"},
  with(splits("light-rare-earths", "heavy-rare-earths"), "ds-holmium-solution-with-rare-earths", "ds-neodymium-electric-engine", "ds-cerium-quality-module"))
u.unlock("quantum-processor", "ds-europium-quantum-processor")
tech("ds-phosphorus", "ds-phosphorus", nil, 300, 60, "alcsg", {"agricultural-science-pack", "ds-gas-separation"},
  {"ds-phosphorus", "ds-fertiliser", "ds-fertilised-bioflux", "ds-selenium-nutrients", "ds-phosphorus-flamethrower-ammo"})
tech("ds-platinum-catalysts", "ds-platinum", nil, 500, 60, "alcspu", {"advanced-asteroid-processing", "ds-mix-separation", "ds-silicon-refining"},
  with(splits("platinum-group-metals"), "ds-palladium-cracking", "ds-ruthenium-ammonia", "ds-iridium-silicon"))
tech("ds-isotopes", base .. "nuclear-fuel-reprocessing.png", {0.8, 1, 0.8}, 1000, 30, "alcp", {"nuclear-fuel-reprocessing", "ds-mix-separation"},
  with(splits("uranium-tailings", "fission-products", "minor-actinides", "irradiated-curium"), "ds-irradiation-chamber", "ds-uranium-processing-with-tailings", "ds-spent-fuel-separation",
    "ds-irradiate-curium", "ds-irradiate-curium-with-actinium", "ds-irradiate-bismuth", "ds-irradiate-bismuth-with-actinium", "ds-irradiate-neptunium", "ds-irradiate-neptunium-with-actinium"))
tech("ds-helium", "ds-helium", nil, 500, 60, "alcsy", {"cryogenic-science-pack", "ds-gas-separation"}, {"ds-air-aquilo"})
u.unlock("kovarex-enrichment-process", "ds-fluorine-enrichment")
u.unlock("space-platform-thruster", "ds-oxygen-oxidizer")
