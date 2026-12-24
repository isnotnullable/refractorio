-- Equipment tiers: what the scripts and the prototypes both need to know.
return function(shared)
  shared.tier_step = 1.5
  local step = shared.tier_step

  -- Tiles of platform that one radiator of normal quality covers.
  shared.radiators = {["ds-radiator"] = shared.radiator_tiles, ["ds-radiator-2"] = 225, ["ds-radiator-3"] = 340}

  -- Each tier divides the speed of spoilage by 1.5, so it comes ever closer to zero and never gets there.
  shared.chillers = {["ds-refrigerated-chest"] = "ds-chest-chiller", ["ds-cryogenic-vault"] = "ds-vault-chiller"}
  for _, name in pairs({"ds-refrigerated-chest", "ds-cryogenic-vault"}) do
    for tier = 2, 3 do
      shared.cooling[name .. "-" .. tier] = 1 - (1 - shared.cooling[name]) / step ^ (tier - 1)
      shared.chillers[name .. "-" .. tier] = shared.chillers[name]
    end
  end

  shared.prospector_radars = {["ds-prospector-radar"] = true, ["ds-prospector-radar-2"] = true, ["ds-prospector-radar-3"] = true}

  -- Tier 2 runs on medium voltage and tier 3 on high.
  for _, name in pairs({"ds-chemical-plant", "ds-electric-mining-drill", "ds-prospector-radar"}) do
    shared.machine_tiers[name .. "-2"] = shared.MV
    shared.machine_tiers[name .. "-3"] = shared.HV
  end
end
