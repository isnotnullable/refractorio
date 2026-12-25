-- Values used by both the prototype stage and the runtime scripts.
local shared = {}

shared.LV, shared.MV, shared.HV = 1, 2, 3
shared.tier_keys = {"lv", "mv", "hv"}

-- Voltage carried by each electric pole. Poles not listed (other mods) are universal.
shared.pole_tiers =
{
  ["small-electric-pole"] = 1,
  ["medium-electric-pole"] = 2,
  ["big-electric-pole"] = 2,
  ["ds-high-voltage-tower"] = 3,
  ["substation"] = 3
}

-- Lowest voltage a machine runs on; anything higher works too. Machines not listed accept anything.
-- Everything needed to settle a planet runs on medium, whose poles need only copper and steel. The electrolyser
-- does too, because it makes the aluminium for high voltage lines.
shared.machine_tiers =
{
  ["assembling-machine-1"] = 1,
  ["ds-jaw-crusher"] = 1,
  ["electric-mining-drill"] = 1,
  ["pumpjack"] = 1,
  ["lab"] = 1,
  ["ds-prospector-radar"] = 1,
  ["assembling-machine-2"] = 2,
  ["chemical-plant"] = 2,
  ["ds-ore-washer"] = 2,
  ["oil-refinery"] = 2,
  ["electric-furnace"] = 2,
  ["recycler"] = 2,
  ["big-mining-drill"] = 2,
  ["ds-deep-drill"] = 2,
  ["ds-electrolyser"] = 2,
  ["foundry"] = 2,
  ["electromagnetic-plant"] = 2,
  ["cryogenic-plant"] = 2,
  ["rocket-silo"] = 2,
  ["assembling-machine-3"] = 3,
  ["centrifuge"] = 3,
  ["ds-ore-centrifuge"] = 3,
  ["beacon"] = 3
}

-- Megawatts a whole network can carry before it overloads.
shared.capacity_mw = {10, 50, 200}

shared.overload =
{
  tolerance = 1.01,         -- statistics read a little over the true load, so a line at exactly its limit must not count
  warning_checks = 6,       -- checks in a row over the limit before poles burn out; one check takes 5 seconds
  loss_per_excess = 0.5,    -- 20% over the limit costs 10% of the poles
  most = 0.15,
  calm_checks = 3,          -- checks in a row under the limit before a network counts as recovered
  repeat_ticks = 10 * 60 * 60 -- a network that never drops below its limit burns again after this long
}

shared.transformers =
{
  ["ds-transformer-mv"] = {low = 1, high = 2, mw = 20},
  ["ds-transformer-hv"] = {low = 2, high = 3, mw = 100}
}
shared.transformer_efficiency = 0.96
shared.transformer_interval = 6

-- Share of the spoil timer removed while cooled.
shared.cooling =
{
  ["ds-refrigerated-chest"] = 0.75,
  ["ds-cryogenic-vault"] = 0.9,
  ["ds-refrigerated-wagon"] = 0.5
}
-- Radioactive decay does not care about temperature.
shared.never_cooled = {["ds-promethium-147"] = true}

shared.radiator_tiles = 150

-- A freezing or overheating machine runs in one of every four periods. Speed modules cannot cancel that.
shared.slowed_one_in = 4

-- Share of the spoil timer removed for a whole platform when every cargo bay on it is a cooled one.
shared.cooled_bay = 0.5

-- Deep deposits on Nauvis: one chance per square cell of land, found only by surveying.
shared.deep =
{
  cell = 30,              -- chunks; a prospector radar covers about 2.7 cells
  clear_radius = 400,     -- tiles around the start without any
  radius = {14, 22},      -- tiles
  amount = 3000000,       -- average at the edge of the clear radius, doubling every 1,500 tiles
  -- Magnetite, chalcopyrite and galena have real deep deposits. Bauxite forms only by weathering at the
  -- surface, and rich hematite by weathering near it, so neither is found deep.
  weights = {{"magnetite", 45}, {"chalcopyrite", 35}, {"galena", 20}}
}

-- Extra ore from each level of mining productivity: 10%, 7.5%, 6%, 5% ... 2.5% at level 10, 0.6% at level 50.
-- The gains shrink towards nothing, but their sum has no upper limit.
function shared.mining_gain(level) return 0.3 / (level + 2) end
-- Level 3 is where the technology becomes endless.
shared.mining_first_scripted_level = 3

-- Speed modules are the way to overclock: twice the speed costs four times the power, so each share of speed costs three of power.
shared.speed_power = 3

-- Each part of 0.2 adds its own values from its own file.
for _, part in pairs({"chemistry", "jobs", "equipment", "power", "shattered", "gate", "table", "radiation"}) do require("shared." .. part)(shared) end

-- Beyond the gate, what charges it, and the particle accelerator, whose discoveries only matter there: finished, but switched off until 0.3 (prototypes/beyond.lua).
shared.beyond = settings.startup["ds-beyond-gate"].value
shared.beyond_technologies = {}
for _, name in pairs({"ds-niobium-refining", "ds-zirconium-refining", "ds-thorium-breeding", "ds-plutonium-refining", "ds-niobium-lines", "ds-niobium-power-beam",
  "ds-niobium-gate-feeder", "ds-gate-cargo", "ds-gate-lining", "ds-gate-igniter", "ds-thruster-4", "ds-nuclear-reactor-4", "ds-particle-accelerator"}) do shared.beyond_technologies[name] = true end
-- Elements that can only be made with those technologies
shared.beyond_elements = {hafnium = true, tantalum = true, protactinium = true}
for _, entry in pairs(shared.discoveries) do shared.beyond_elements[entry[1]] = true end

return shared
