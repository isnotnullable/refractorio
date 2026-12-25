data:extend(
{
  {type = "bool-setting", name = "ds-voltage-enabled", setting_type = "runtime-global", default_value = true, order = "a"},
  {type = "bool-setting", name = "ds-overload-burnout", setting_type = "runtime-global", default_value = true, order = "b"},
  {type = "bool-setting", name = "ds-space-temperature", setting_type = "runtime-global", default_value = true, order = "c"},
  {type = "bool-setting", name = "ds-debris", setting_type = "runtime-global", default_value = true, order = "d"},
  {type = "bool-setting", name = "ds-radiation", setting_type = "runtime-global", default_value = true, order = "e"},
  -- The dimensions wait for 0.3. The test mod turns this on.
  {type = "bool-setting", name = "ds-beyond-gate", setting_type = "startup", default_value = false, forced_value = false, hidden = true}
})
