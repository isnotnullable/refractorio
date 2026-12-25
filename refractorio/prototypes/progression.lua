-- The technologies that join the parts of 0.2 to each other, and the relict science pack. The parts add their own recipes.
local u = require("prototypes.util")
local tech = u.tech
local base = "__base__/graphics/technology/"
local space = "__space-age__/graphics/technology/"

local relict_tint = {0.62, 0.78, 1.00}
local pack = table.deepcopy(data.raw.item["promethium-science-pack"])
pack.name = "ds-relict-science-pack"
pack.icons = {{icon = data.raw.item["cryogenic-science-pack"].icon, tint = relict_tint}}
pack.icon = nil
pack.order = "k[ds-relict]"
pack.localised_description = nil
data:extend({pack})
for _, lab in pairs({"lab", "biolab"}) do table.insert(data.raw.lab[lab].inputs, "ds-relict-science-pack") end

-- Lines
tech("ds-extra-high-voltage", base .. "electric-energy-distribution-2.png", {0.80, 1.00, 0.70}, 500, 60, "alcsm", {"ds-high-voltage", "ds-refractory-metals", "electric-energy-distribution-2"}, {})
tech("ds-ultra-high-voltage", base .. "electric-energy-distribution-2.png", {1.00, 0.95, 0.55}, 1000, 60, "alcsmeg", {"ds-extra-high-voltage", "ds-rare-earths", "ds-phosphorus"}, {})
tech("ds-superconducting-lines", base .. "electric-energy-distribution-2.png", {0.60, 0.90, 1.00}, 2000, 60, "alcsmegy", {"ds-ultra-high-voltage", "ds-helium"}, {})

-- The shattered planet. Nothing on this path asks for an agricultural pack, which spoils on the long flight.
tech("ds-discovery-shattered-planet", space .. "vulcanus.png", {0.60, 0.66, 0.85}, 3000, 60, "alcspumey", {"stellar-discovery-solar-system-edge", "ds-helium"}, {})
tech("ds-relict-science-pack", "ds-relict-science-pack", nil, 2000, 60, "alcsmey", {"ds-discovery-shattered-planet"}, {})
tech("ds-gate", space .. "fusion-reactor.png", {0.70, 0.60, 1.00}, 5000, 60, "alcspumeyr", {"ds-relict-science-pack", "ds-superconducting-lines"}, {})

-- The four metals of the dimensions
local metals = {{"ds-niobium-refining", "ds-niobium"}, {"ds-zirconium-refining", "ds-zirconium"}, {"ds-thorium-breeding", "ds-thorium"}, {"ds-plutonium-refining", "ds-plutonium"}}
for _, entry in pairs(metals) do tech(entry[1], entry[2], nil, 1000, 60, "alcspumeyr", {"ds-gate", entry[1] == "ds-zirconium-refining" and "ds-olivine-processing" or nil}, {}) end
for _, recipe in pairs({"ds-crush-columbite", "ds-niobium", "ds-tantalum-supercapacitor"}) do u.unlock("ds-niobium-refining", recipe) end
for _, recipe in pairs({"ds-crush-zircon", "ds-zirconium"}) do u.unlock("ds-zirconium-refining", recipe) end
for _, recipe in pairs({"ds-crush-thorite", "ds-thorium", "ds-irradiate-thorium", "ds-irradiate-thorium-with-actinium"}) do u.unlock("ds-thorium-breeding", recipe) end
-- Spent fuel gives plutonium long before the gate, so mixed fuel comes with it.
u.unlock("ds-isotopes", "ds-mixed-fuel-cell")
for _, recipe in pairs({"ds-crush-plutonium-ore", "ds-plutonium"}) do u.unlock("ds-plutonium-refining", recipe) end
