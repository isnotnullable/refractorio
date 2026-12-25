-- ticks: 1900
-- Radiation: what radiates, how it falls with distance, what protects, and what it costs.
local L = require("lib")
local out, mk = L.out, L.mk
local rules = require("__refractorio__/shared").radiation
local part = require("__refractorio__/scripts/radiation")
local function dose(c) return remote.call("refractorio", "radiation_dose", c) end
local function expose(c) return remote.call("refractorio", "radiation_expose", c) end
local function near(a, b) return math.abs(a - b) < 0.02 end
local at = 0
-- A lone character on empty ground, far from every other test
local function place(s) at = at + 40 return mk(s, "character", -480 + at % 960, -400 + math.floor(at / 960) * 40) end
local function chest(c, name, dx, item, count) local e = mk(c.surface, name, c.position.x + dx, c.position.y) if item then e.insert{name = item, count = count} end return e end

script.on_init(function()
  local s = L.lab(1000)
  local c = place(s)
  out("nothing around, no radiation", dose(c) == 0 and expose(c) == 0 and c.health == 250, dose(c))
  chest(c, "steel-chest", 1, "uranium-238", 1000) chest(c, "steel-chest", 2, "uranium-235", 500) chest(c, "steel-chest", 3, "uranium-fuel-cell", 200) chest(c, "steel-chest", 4, "ds-thorium", 500)
  out("uranium, thorium and fresh fuel harm nobody", dose(c) == 0, dose(c))

  -- Every radioactive item, in the pocket
  local wrong = {}
  for name, level in pairs(rules.items) do
    local one = place(s) one.insert{name = name, count = 25}
    if not near(dose(one), 5 * rules.levels[level]) then wrong[name] = dose(one) end
  end
  out("all " .. table_size(rules.items) .. " radioactive items radiate by their level", next(wrong) == nil and table_size(rules.items) == 23, serpent.line(wrong))
  local missing = {}
  for name, item in pairs(prototypes.item) do if name:find("^ds%-") and item.get_spoil_ticks() > 0 and not rules.items[name] then missing[#missing + 1] = name end end
  out("everything that decays does", #missing == 0, serpent.line(missing))

  -- Distance
  local last, falling, list = 99, true, {}
  for _, d in pairs{1, 2, 4, 6, 8, 9} do
    local one = place(s) chest(one, "steel-chest", d, "ds-radium", 100)
    local now = dose(one) falling = falling and (now < last or now == 0) last = now list[#list + 1] = string.format("%d: %.2f", d, now)
  end
  out("it falls with distance and ends after 8 tiles", falling and last == 0, serpent.line(list))
  local carried, beside = place(s), place(s)
  carried.insert{name = "ds-radium", count = 100} chest(beside, "steel-chest", 1, "ds-radium", 100)
  out("carrying is worst", near(dose(carried), 10) and dose(beside) < 10 and dose(beside) > 7, dose(carried) .. " against " .. dose(beside))
  local one, four = place(s), place(s)
  one.insert{name = "ds-radium", count = 25} four.insert{name = "ds-radium", count = 100}
  out("four times as much harms twice as much", near(dose(four), 2 * dose(one)), dose(one) .. " and " .. dose(four))
  local much = place(s) chest(much, "steel-chest", 1, "ds-radium", 4000)
  out("never more than the limit", dose(much) == rules.limit, dose(much))

  -- Where it can be
  local places = {}
  local function check(name, build) local who = place(s) build(who, who.position.x, who.position.y) if not (dose(who) > 0.5) then places[#places + 1] = name end end
  check("belt", function(_, x, y) local b = mk(s, "transport-belt", x + 1.5, y) for i = 1, 2 do local line = b.get_transport_line(i) for p = 0, 0.75, 0.25 do line.insert_at(p, {name = "ds-radium"}) end end end)
  check("ground", function(_, x, y) s.create_entity{name = "item-on-ground", position = {x + 1, y}, stack = {name = "ds-radium", count = 20}} end)
  check("machine", function(_, x, y) local m = mk(s, "ds-ore-centrifuge", x + 3, y) m.set_recipe("ds-split-radium-from-uranium-tailings") m.insert{name = "ds-uranium-tailings", count = 20} m.get_output_inventory().insert{name = "ds-radium", count = 10} end)
  check("other player", function(_, x, y) mk(s, "character", x + 2, y).insert{name = "ds-radium", count = 20} end)
  check("car", function(_, x, y) mk(s, "car", x + 3, y).insert{name = "ds-radium", count = 20} end)
  check("logistic chest", function(_, x, y) mk(s, "storage-chest", x + 1, y).insert{name = "ds-radium", count = 20} end)
  check("hand of an inserter", function(_, x, y) mk(s, "inserter", x + 1, y).held_stack.set_stack{name = "ds-radium", count = 1} end)
  for _, robot in pairs{"logistic-robot", "construction-robot"} do
    check(robot, function(_, x, y) mk(s, robot, x + 1, y).get_inventory(defines.inventory.robot_cargo).insert{name = "ds-radium", count = 1} end)
  end
  out("it comes from belts, ground, machines, players, cars, chests, inserters and robots", #places == 0, serpent.line(places))

  -- Shielding
  local safe = place(s) chest(safe, "ds-lead-chest", 1, "ds-radium", 2000)
  out("a lead-lined chest keeps it in", dose(safe) == 0, dose(safe))
  local chamber = place(s) local m = mk(s, "ds-irradiation-chamber", chamber.position.x + 3, chamber.position.y) m.set_recipe("ds-irradiate-neptunium") m.insert{name = "ds-neptunium", count = 100}
  local reactor = mk(s, "nuclear-reactor", chamber.position.x - 4, chamber.position.y) reactor.get_inventory(defines.inventory.burnt_result).insert{name = "depleted-uranium-fuel-cell", count = 50}
  out("so do irradiation chambers and reactors", dose(chamber) == 0, dose(chamber))
  local driver = place(s) chest(driver, "steel-chest", 3, "ds-radium", 1000)
  local before = dose(driver) local tank = mk(s, "tank", driver.position.x, driver.position.y + 3) tank.set_driver(driver)
  out("nothing gets into a tank", before > 5 and driver.vehicle == tank and dose(driver) == 0, before .. " then " .. dose(driver))
  tank.insert{name = "ds-radium", count = 100}
  out("except from its own trunk", dose(driver) >= 9.9, dose(driver))
  tank.clear_items_inside() driver.insert{name = "ds-radium", count = 100}
  out("but what the driver carries does harm", dose(driver) >= 9.9, dose(driver))

  -- Harm
  local worn = {}
  for name, share in pairs(rules.armour) do
    local who = place(s) who.insert{name = "ds-radium", count = 100} who.get_inventory(defines.inventory.character_armor).insert{name = name}
    local harm = expose(who)
    if not (near(harm, 10 * (1 - share) - 1) and near(who.health, who.max_health - harm)) then worn[name] = harm end
  end
  out("each armour takes its share", next(worn) == nil and table_size(rules.armour) == 6, serpent.line(worn))
  local shielded = place(s) shielded.insert{name = "ds-radium", count = 100}
  shielded.get_inventory(defines.inventory.character_armor).insert{name = "power-armor-mk2"}
  local shield = shielded.grid.put{name = "energy-shield-mk2-equipment"} shield.shield = shield.max_shield
  local harm = expose(shielded)
  out("an energy shield does not", near(harm, 2) and near(shielded.health, 248) and shield.shield == shield.max_shield, shielded.health)
  local slight = place(s) slight.insert{name = "ds-plutonium", count = 90}
  out("a little plutonium is harmless", dose(slight) > 0 and expose(slight) == 0 and slight.health == 250, dose(slight))
  storage.who = place(s) storage.who.insert{name = "ds-radium", count = 100}

  -- Passengers of a platform cannot walk away from its hub.
  local platform = L.platform("ship", "nauvis", 5)
  platform.hub.insert{name = "depleted-uranium-fuel-cell", count = 1000}
  local passenger = platform.surface.create_entity{name = "character", position = platform.hub.position, force = "player"}
  out("the hub of a platform is sealed", dose(passenger) == 0, dose(passenger))

  -- The gauge and its message, on a stand-in for a player
  storage.radiation = {warned = {}, from = 0}
  local said, top = {}, {}
  function top.add(spec) local label = {style = {}, spec = spec, destroy = function() top[spec.name] = nil end} top[spec.name] = label return label end
  local somebody = {index = 1, gui = {top = top}, print = function(text) said[#said + 1] = text[1] end}
  local ran, fault = pcall(function() part.show(somebody, 3.21) part.show(somebody, 7) end)
  local label = top["ds-radiation-gauge"]
  out("the gauge shows it, with one explanation", ran and label and label.caption[2] == "7.0" and #said == 1 and said[1] == "ds-radiation.first", fault or serpent.line(said))
  part.show(somebody, 0)
  out("and goes away", top["ds-radiation-gauge"] == nil, "")
  storage.radiation = nil

  -- Time it costs in the middle of a dense factory
  local busy = place(s) local x, y = busy.position.x, busy.position.y
  for i = -8, 8 do for j = -8, 8 do if i ~= 0 or j ~= 0 then local b = mk(s, "transport-belt", x + i, y + j, {direction = defines.direction.east}) for k = 1, 2 do b.get_transport_line(k).insert_at(0.5, {name = "iron-plate"}) end end end end
  local timer = helpers.create_profiler() for _ = 1, 100 do dose(busy) end timer.stop() timer.divide(100)
  log({"", "TESTINFO one player among 288 belts: ", timer, " once a second"})
end)
script.on_nth_tick(60, function(e)
  if e.tick == 0 or storage.over then return end
  local who = storage.who
  if e.tick == 600 then out("health falls steadily, without healing", near(who.health, 250 - 9 * 9), who.health) end
  expose(who)
  if who.valid and e.tick < 1800 then return end
  storage.over = true
  local bodies = game.surfaces.lab.count_entities_filtered{type = "character-corpse"}
  out("100 radium in the pocket kill in 28 seconds and leave a body", not who.valid and e.tick / 60 == 28 and bodies == 1, e.tick / 60)
  L.done()
end)
