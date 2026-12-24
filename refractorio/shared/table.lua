-- The particle accelerator: what it fires at what, to find the elements that exist in name only.
return function(shared)
  shared.machine_tiers["ds-particle-accelerator"] = shared.UHV
  shared.accelerator_mw = 900
  -- Target, beam and seconds. These are the reactions that first made each element, or close to them.
  shared.discoveries =
  {
    {"astatine", {"ds-bismuth", 5}, {"ds-helium", 200}, 120},
    {"francium", {"ds-gold", 20}, {"ds-oxygen", 200}, 120},
    {"fermium", {"ds-curium", 5}, {"ds-hydrogen", 200}, 180},
    {"mendelevium", {"ds-einsteinium", 1}, {"ds-helium", 200}, 180},
    {"nobelium", {"ds-curium", 5}, {"carbon", 20}, 180},
    {"lawrencium", {"ds-californium", 2}, {"ds-boron", 5}, 240},
    {"rutherfordium", {"ds-plutonium", 5}, {"ds-neon", 200}, 240},
    {"dubnium", {"ds-americium", 5}, {"ds-neon", 200}, 240},
    {"seaborgium", {"ds-californium", 2}, {"ds-oxygen", 200}, 240},
    {"bohrium", {"ds-bismuth", 10}, {"ds-chromium", 20}, 300},
    {"hassium", {"ds-lead-plate", 50}, {"iron-plate", 20}, 300},
    {"meitnerium", {"ds-bismuth", 10}, {"iron-plate", 20}, 300},
    {"darmstadtium", {"ds-lead-plate", 50}, {"ds-nickel", 20}, 360},
    {"roentgenium", {"ds-bismuth", 10}, {"ds-nickel", 20}, 360},
    {"copernicium", {"ds-lead-plate", 50}, {"ds-zinc", 20}, 360},
    {"nihonium", {"ds-bismuth", 10}, {"ds-zinc", 20}, 420},
    {"flerovium", {"ds-plutonium", 10}, {"ds-calcium", 20}, 480},
    {"moscovium", {"ds-americium", 10}, {"ds-calcium", 20}, 480},
    {"livermorium", {"ds-curium", 10}, {"ds-calcium", 20}, 540},
    {"tennessine", {"ds-berkelium", 5}, {"ds-calcium", 20}, 600},
    {"oganesson", {"ds-californium", 5}, {"ds-calcium", 20}, 600}
  }
end
