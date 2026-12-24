-- Numbers of the shattered planet.
return function(shared)
  local machine_tiers = shared.machine_tiers
  machine_tiers["ds-core-tap"] = shared.LV
  machine_tiers["ds-core-drill"] = shared.HV
  machine_tiers["ds-debris-shield"] = shared.HV

  shared.shattered =
  {
    planet = "shattered-planet",
    pressure = 20,           -- no other place has this pressure, so recipes and buildings can ask for it
    ground = 80,             -- tiles of solid ground around the landing place
    patch_distance = 50,     -- of the first patch of every resource from the landing place
    patch_radius = 13,
    orbit_share = 0.2        -- of the asteroids over Aquilo that come over this planet and at the edge of the solar system
  }

  shared.debris =
  {
    quiet = 60 * 60 * 60,    -- ticks after the first landing without any
    every = {60 * 60, 3 * 60 * 60}, -- between two rocks
    spread = 3,              -- tiles a rock may miss its building by
    radius = 3,              -- tiles around the impact
    damage = 200,
    shield_range = 40        -- tiles to every side of a shield
  }
end
