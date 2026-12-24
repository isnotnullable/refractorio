-- ticks: 800
-- Overclocking with speed modules: every share of speed costs three of power, so twice the speed costs four times the power.
local L = require("lib")
local out, mk = L.out, L.mk
local function near(a, b) return math.abs(a - b) <= math.abs(b) * 0.02 + 1e-9 end

script.on_init(function()
  local s = L.lab(2000)
  local t = {} storage.t = t
  for name, want in pairs({["speed-module"] = {0.2, 0.6}, ["speed-module-2"] = {0.3, 0.9}, ["speed-module-3"] = {0.5, 1.5}}) do
    local e = prototypes.item[name].module_effects
    out(name .. " costs three times its speed", near(e.speed, want[1]) and near(e.consumption, want[2]), serpent.line(e))
  end
  local e3 = prototypes.item["efficiency-module-3"].module_effects
  out("other modules keep their price", near(e3.consumption, -0.5) and near(prototypes.item["productivity-module-3"].module_effects.consumption, 0.8), serpent.line(e3))
  out("drilling mud stays free of extra power", (prototypes.item["ds-drilling-mud"].module_effects.consumption or 0) == 0, "")
  out("the switch is gone", not prototypes.custom_input["ds-overclock"] and not prototypes.shortcut["ds-overclock-tool"] and not prototypes.item["ds-overclock-tool"], "")

  local function machine(key, x, name, modules, quality)
    local m = mk(s, name, x, 0, {quality = quality}) m.force.recipes["engine-unit"].enabled = true m.set_recipe("engine-unit")
    for _, item in pairs({"steel-plate", "iron-gear-wheel", "pipe", "pipe"}) do m.insert{name = item, count = 40} end
    for _, module in pairs(modules or {}) do m.get_module_inventory().insert(module) end
    local pole = mk(s, "substation", x - 3, 0) pole.get_wire_connector(L.C.pole_copper, true).disconnect_all() L.src(s, x - 3, -3, 8e9)
    t[key] = {m = m, pole = pole}
  end
  local two, four = {{name = "speed-module-3", count = 2}}, {{name = "speed-module-3", count = 4}}
  machine("plain", 0, "assembling-machine-3") machine("twice", 24, "assembling-machine-3", two)
  machine("thrice", 48, "assembling-machine-3", four)
  machine("mixed", 72, "assembling-machine-3", {{name = "speed-module-3", count = 2}, {name = "efficiency-module-3", count = 2}})
  machine("legendary", 96, "assembling-machine-3", nil, "legendary") machine("legendary-twice", 120, "assembling-machine-3", two, "legendary")
  machine("beacon", 144, "assembling-machine-3") mk(s, "beacon", 144, 3).insert{name = "speed-module-3", count = 2}
  for name, slots in pairs({["assembling-machine-1"] = 0, ["ds-cell-charger"] = 0, ["ds-particle-accelerator"] = 0, ["burner-mining-drill"] = 0}) do
    out(name .. " takes no modules", prototypes.entity[name].module_inventory_size == slots, prototypes.entity[name].module_inventory_size)
  end
end)

local function progress(m) return m.products_finished + m.crafting_progress end
local function used(x) return x.pole.electric_network.parent_network.statistics.get_input_count{name = x.m.name, quality = x.m.quality.name} end
script.on_event(defines.events.on_tick, function(event)
  local t = storage.t
  if event.tick == 100 then for _, x in pairs(t) do x.p, x.e = progress(x.m), used(x) end end
  if event.tick == 400 then
    local function rate(key)
      local x = t[key]
      return progress(x.m) - x.p, (used(x) - x.e) / 5 - x.m.prototype.electric_energy_source_prototype.drain * 60
    end
    for _, w in pairs({{"twice", "plain", 2, 4}, {"thrice", "plain", 3, 7}, {"mixed", "plain", 2, 3}, {"legendary-twice", "legendary", 2, 4}, {"beacon", "plain", 2.5, 5.5}}) do
      local speed, watts = rate(w[1]) local speed0, watts0 = rate(w[2])
      out(w[1] .. ": speed times " .. w[3], near(speed / speed0, w[3]), speed / speed0)
      out(w[1] .. ": power times " .. w[4], near(watts / watts0, w[4]), watts / watts0)
    end
    L.done()
  end
end)
