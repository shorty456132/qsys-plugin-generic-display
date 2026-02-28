-- ── Setup Controls ────────────────────────────────────────────────────────────

table.insert(ctrls, {
  Name = "Make",
  ControlType = "Text",
  Count = 1,
  UserPin = true,
  PinStyle = "Both",
})

table.insert(ctrls, {
  Name = "Model",
  ControlType = "Text",
  Count = 1,
  UserPin = true,
  PinStyle = "Both",
})

table.insert(ctrls, {
  Name = "IP Address",
  ControlType = "Text",
  Count = 1,
  UserPin = true,
  PinStyle = "Both",
})

table.insert(ctrls, {
  Name = "Port",
  ControlType = "Text",
  Count = 1,
  UserPin = true,
  PinStyle = "Both",
})

table.insert(ctrls, {
  Name = "Connection Type",
  ControlType = "Text",
  Count = 1,
  UserPin = true,
  PinStyle = "Both",
})

table.insert(ctrls, {
  Name = "Status",
  ControlType = "Indicator",
  IndicatorType = "Status",
  Count = 1,
  UserPin = true,
  PinStyle = "Output",
})

-- ── Power Controls ────────────────────────────────────────────────────────────

table.insert(ctrls, {
  Name = "Power On",
  ControlType = "Button",
  ButtonType = "Momentary",
  Count = 1,
  UserPin = true,
  PinStyle = "Input",
})

table.insert(ctrls, {
  Name = "Power Off",
  ControlType = "Button",
  ButtonType = "Momentary",
  Count = 1,
  UserPin = true,
  PinStyle = "Input",
})

table.insert(ctrls, {
  Name = "Power Toggle",
  ControlType = "Button",
  ButtonType = "Momentary",
  Count = 1,
  UserPin = true,
  PinStyle = "Input",
})

table.insert(ctrls, {
  Name = "Power Status",
  ControlType = "Indicator",
  IndicatorType = "Led",
  Count = 1,
  UserPin = true,
  PinStyle = "Output",
})

-- ── Volume Controls ───────────────────────────────────────────────────────────

table.insert(ctrls, {
  Name = "Volume",
  ControlType = "Knob",
  ControlUnit = "Integer",
  Min = 0,
  Max = 100,
  Count = 1,
  UserPin = true,
  PinStyle = "Both",
})

table.insert(ctrls, {
  Name = "Mute",
  ControlType = "Button",
  ButtonType = "Toggle",
  Count = 1,
  UserPin = true,
  PinStyle = "Both",
})

-- ── Input Controls ────────────────────────────────────────────────────────────

table.insert(ctrls, {
  Name = "Input Select",
  ControlType = "Text",
  Count = 1,
  UserPin = true,
  PinStyle = "Both",
})

table.insert(ctrls, {
  Name = "Input Status",
  ControlType = "Indicator",
  IndicatorType = "Text",
  Count = 1,
  UserPin = true,
  PinStyle = "Output",
})
