-- Voltage tiers 4 to 7, the platform relay, beams between planets and power cells.
return function(shared)
  shared.EHV, shared.UHV, shared.SC, shared.NB = 4, 5, 6, 7
  for tier, key in pairs({[4] = "ehv", [5] = "uhv", [6] = "sc", [7] = "nb"}) do shared.tier_keys[tier] = key end
  for tier, mw in pairs({[4] = 500, [5] = 1000, [6] = 5000, [7] = 20000}) do shared.capacity_mw[tier] = mw end

  local poles = shared.pole_tiers
  poles["ds-extra-high-tower"], poles["ds-extra-high-substation"] = shared.EHV, shared.EHV
  poles["ds-ultra-high-tower"], poles["ds-ultra-high-substation"] = shared.UHV, shared.UHV
  poles["ds-superconducting-tower"] = shared.SC
  poles["ds-niobium-tower"] = shared.NB

  local transformers = shared.transformers
  transformers["ds-transformer-ehv"] = {low = shared.HV, high = shared.EHV, mw = 400}
  transformers["ds-transformer-uhv"] = {low = shared.EHV, high = shared.UHV, mw = 1000}
  transformers["ds-transformer-sc"] = {low = shared.UHV, high = shared.SC, mw = 2000, efficiency = 0.98}
  transformers["ds-transformer-nb"] = {low = shared.SC, high = shared.NB, mw = 10000, efficiency = 1}

  -- Ticks between two moves of energy by relays and beams. Buffers hold two of them at full rating.
  shared.link_interval = 15

  shared.relay = {station_mw = 200, receiver_mw = 200, relay_mw = 200}
  -- Share lost on each hop through a relay: up to it, and down from it.
  shared.relay_loss = {["ds-platform-relay"] = 0.05, ["ds-rubidium-platform-relay"] = 0.02}

  shared.beam =
  {
    receiver_mw = 5000,
    far_planet = "shattered-planet",   -- has its own class, whatever its distance
    relay_at = "solar-system-edge",    -- where a relay platform must stand for it
    -- K in the curve: delivered = K x sent / (K + sent). `km` is the length of the shortest route.
    ranges =
    {
      {technology = "ds-power-beam", km = 15000, gw = 16},
      {technology = "ds-long-power-beam", km = 30000, gw = 12},
      {technology = "ds-deep-space-power-beam", gw = 8}
    },
    -- `mw` is 90% of the limit of the line a transmitter stands on.
    transmitters =
    {
      ["ds-beam-transmitter"] = {mw = 900, factor = 1, tier = shared.UHV},
      ["ds-caesium-beam-transmitter"] = {mw = 900, factor = 1.5, tier = shared.UHV},
      ["ds-niobium-beam-transmitter"] = {mw = 18000, factor = 10, tier = shared.NB}
    }
  }

  shared.charger = {mw = 50, loss = 0.1}   -- a tenth more goes in than comes out
  shared.cells =
  {
    {key = "lead", gj = 1, mw = 2, rocket = 50, wear = 0.05},
    {key = "nickel", gj = 5, mw = 5, rocket = 100, wear = 0.02},
    {key = "lithium", gj = 25, mw = 20, rocket = 100, wear = 0.005}
  }

  local machines = shared.machine_tiers
  machines["ds-relay-ground-station"] = shared.HV
  machines["ds-cell-charger"] = shared.HV
  for name, spec in pairs(shared.beam.transmitters) do machines[name] = spec.tier end
end
