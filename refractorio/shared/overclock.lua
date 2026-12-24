-- Overclocking: every machine can work at twice its speed for four times its power, whatever modules and beacons it has.
return function(shared)
  shared.overclock =
  {
    speed = 2, power = 4,
    floor = 0.2,    -- the game never lets modules push speed or power below this share
    interval = 10,  -- ticks between two looks at a part of the overclocked machines, to follow changes of modules
    rounds = 12,    -- looks needed to see all of them, so two seconds,
    most = 100      -- unless there are so many that one look would pass this number
  }
  -- The kinds of machine whose speed the game lets a script change
  shared.overclock_types = {"assembling-machine", "furnace", "lab", "mining-drill", "rocket-silo"}
end
