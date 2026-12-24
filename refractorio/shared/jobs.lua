-- Values of the byproduct jobs used by both prototypes and scripts.
return function(shared)
  shared.machine_tiers["ds-lutetium-lab"] = shared.MV

  -- Tiles around you that a sampling kit reads.
  shared.sample_reach = {["ds-sampling-kit"] = 48, ["ds-thulium-sampling-kit"] = 120}

  -- Share of the usual heat that a machine on a freezing platform takes from such a pipe.
  shared.insulated = {["ds-insulated-heat-pipe"] = 0.5}

  -- Deep uranium stays off every survey until a radon tracer has found it. Uranium goes much further than iron, so there is less of it.
  table.insert(shared.deep.weights, {"uraninite", 10, ore = "uranium-ore", share = 0.25, traced = true})
  shared.tracer_reach = 1000 -- tiles
  -- The tracer is radon, so it decays with it.
  shared.never_cooled["ds-radon-tracer"] = true

  -- Fuel for the radioisotope generator and the polonium heater, in megajoules.
  shared.radioisotope_fuel = {["ds-plutonium-238"] = 1200, ["ds-americium"] = 3600}
  shared.polonium_fuel = 240
end
