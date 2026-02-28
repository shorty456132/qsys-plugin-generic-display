local CurrentPage = PageNames[props["page_index"].Value]

-- ── CONTROL PAGE ──────────────────────────────────────────────────────────────
if CurrentPage == "Control" then

  -- Plugin canvas
  table.insert(graphics, {
    Type = "GroupBox",
    Fill = { 30, 30, 30 },
    StrokeColor = { 30, 30, 30 },
    StrokeWidth = 0,
    CornerRadius = 0,
    Position = { 0, 0 },
    Size = { 460, 470 },
    ZOrder = -10
  })

  -- ── Power section ────────────────────────────────────────────────────────

  table.insert(graphics, {
    Type = "GroupBox",
    Text = "Power",
    Fill = { 50, 50, 50 },
    Color = { 210, 210, 210 },
    StrokeColor = { 75, 75, 75 },
    StrokeWidth = 1,
    CornerRadius = 8,
    Font = "Roboto",
    FontSize = 11,
    Position = { 10, 10 },
    Size = { 440, 115 },
    ZOrder = -5
  })

  -- Power status row
  table.insert(graphics, {
    Type = "Label",
    Text = "Power Status",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Right",
    Position = { 22, 40 },
    Size = { 100, 18 }
  })

  layout["Power Status"] = {
    PrettyName = "Power~Power Status",
    Style = "Led",
    Position = { 130, 40 },
    Size = { 18, 18 },
    Color = { 0, 220, 80 },
    OffColor = { 100, 20, 20 },
    UnlinkOffColor = true
  }

  -- Power buttons
  layout["Power On"] = {
    PrettyName = "Power~Power On",
    Style = "Button",
    ButtonStyle = "Momentary",
    ButtonVisualStyle = "Flat",
    Legend = "Power On",
    Position = { 22, 70 },
    Size = { 125, 32 },
    Color = { 20, 180, 70 },
    OffColor = { 20, 180, 70 },
    UnlinkOffColor = false,
    FontSize = 12,
    Font = "Roboto",
    CornerRadius = 6
  }

  layout["Power Off"] = {
    PrettyName = "Power~Power Off",
    Style = "Button",
    ButtonStyle = "Momentary",
    ButtonVisualStyle = "Flat",
    Legend = "Power Off",
    Position = { 157, 70 },
    Size = { 125, 32 },
    Color = { 190, 40, 40 },
    OffColor = { 190, 40, 40 },
    UnlinkOffColor = false,
    FontSize = 12,
    Font = "Roboto",
    CornerRadius = 6
  }

  layout["Power Toggle"] = {
    PrettyName = "Power~Power Toggle",
    Style = "Button",
    ButtonStyle = "Momentary",
    ButtonVisualStyle = "Flat",
    Legend = "Toggle",
    Position = { 292, 70 },
    Size = { 125, 32 },
    Color = { 80, 130, 190 },
    OffColor = { 80, 130, 190 },
    UnlinkOffColor = false,
    FontSize = 12,
    Font = "Roboto",
    CornerRadius = 6
  }

  -- ── Volume & Mute section ────────────────────────────────────────────────

  table.insert(graphics, {
    Type = "GroupBox",
    Text = "Volume & Mute",
    Fill = { 50, 50, 50 },
    Color = { 210, 210, 210 },
    StrokeColor = { 75, 75, 75 },
    StrokeWidth = 1,
    CornerRadius = 8,
    Font = "Roboto",
    FontSize = 11,
    Position = { 10, 135 },
    Size = { 440, 110 },
    ZOrder = -5
  })

  table.insert(graphics, {
    Type = "Label",
    Text = "Mute",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Center",
    Position = { 22, 160 },
    Size = { 90, 18 }
  })

  layout["Mute"] = {
    PrettyName = "Volume~Mute",
    Style = "Button",
    ButtonStyle = "Toggle",
    ButtonVisualStyle = "Flat",
    Legend = "Mute",
    Position = { 22, 182 },
    Size = { 90, 34 },
    Color = { 210, 140, 20 },
    OffColor = { 65, 65, 65 },
    UnlinkOffColor = true,
    FontSize = 12,
    Font = "Roboto",
    CornerRadius = 6
  }

  table.insert(graphics, {
    Type = "Label",
    Text = "Volume",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Left",
    Position = { 128, 160 },
    Size = { 60, 18 }
  })

  layout["Volume"] = {
    PrettyName = "Volume~Volume",
    Style = "Fader",
    Position = { 128, 182 },
    Size = { 308, 34 },
    FontSize = 11,
    Color = { 80, 130, 190 },
    CornerRadius = 4
  }

  -- ── Input section ────────────────────────────────────────────────────────

  table.insert(graphics, {
    Type = "GroupBox",
    Text = "Input",
    Fill = { 50, 50, 50 },
    Color = { 210, 210, 210 },
    StrokeColor = { 75, 75, 75 },
    StrokeWidth = 1,
    CornerRadius = 8,
    Font = "Roboto",
    FontSize = 11,
    Position = { 10, 255 },
    Size = { 440, 110 },
    ZOrder = -5
  })

  table.insert(graphics, {
    Type = "Label",
    Text = "Select Input",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Right",
    Position = { 22, 287 },
    Size = { 100, 20 }
  })

  layout["Input Select"] = {
    PrettyName = "Input~Input Select",
    Style = "ComboBox",
    Position = { 130, 285 },
    Size = { 290, 24 },
    FontSize = 11,
    Color = { 210, 210, 210 },
    CornerRadius = 4
  }

  table.insert(graphics, {
    Type = "Label",
    Text = "Active Input",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Right",
    Position = { 22, 323 },
    Size = { 100, 20 }
  })

  layout["Input Status"] = {
    PrettyName = "Input~Input Status",
    Style = "Text",
    Position = { 130, 321 },
    Size = { 290, 24 },
    FontSize = 11,
    Color = { 180, 180, 180 },
    CornerRadius = 4
  }

  -- ── Build version ────────────────────────────────────────────────────────

  table.insert(graphics, {
    Type = "Label",
    Text = "v" .. PluginInfo.BuildVersion,
    Color = { 100, 100, 100 },
    Font = "Roboto",
    FontSize = 10,
    HTextAlign = "Left",
    Position = { 14, 448 },
    Size = { 200, 16 }
  })

-- ── SETUP PAGE ────────────────────────────────────────────────────────────────
elseif CurrentPage == "Setup" then

  -- Plugin canvas
  table.insert(graphics, {
    Type = "GroupBox",
    Fill = { 30, 30, 30 },
    StrokeColor = { 30, 30, 30 },
    StrokeWidth = 0,
    CornerRadius = 0,
    Position = { 0, 0 },
    Size = { 460, 470 },
    ZOrder = -10
  })

  -- ── Device Configuration section ─────────────────────────────────────────

  table.insert(graphics, {
    Type = "GroupBox",
    Text = "Device Configuration",
    Fill = { 50, 50, 50 },
    Color = { 210, 210, 210 },
    StrokeColor = { 75, 75, 75 },
    StrokeWidth = 1,
    CornerRadius = 8,
    Font = "Roboto",
    FontSize = 11,
    Position = { 10, 10 },
    Size = { 440, 245 },
    ZOrder = -5
  })

  -- Make row
  table.insert(graphics, {
    Type = "Label",
    Text = "Make",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Right",
    Position = { 22, 43 },
    Size = { 85, 20 }
  })

  layout["Make"] = {
    PrettyName = "Setup~Make",
    Style = "ComboBox",
    Position = { 115, 41 },
    Size = { 315, 24 },
    FontSize = 11,
    Color = { 210, 210, 210 },
    CornerRadius = 4
  }

  -- Model row
  table.insert(graphics, {
    Type = "Label",
    Text = "Model",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Right",
    Position = { 22, 79 },
    Size = { 85, 20 }
  })

  layout["Model"] = {
    PrettyName = "Setup~Model",
    Style = "ComboBox",
    Position = { 115, 77 },
    Size = { 315, 24 },
    FontSize = 11,
    Color = { 210, 210, 210 },
    CornerRadius = 4
  }

  -- IP Address row
  table.insert(graphics, {
    Type = "Label",
    Text = "IP Address",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Right",
    Position = { 22, 115 },
    Size = { 85, 20 }
  })

  layout["IP Address"] = {
    PrettyName = "Setup~IP Address",
    Style = "Text",
    Position = { 115, 113 },
    Size = { 200, 24 },
    FontSize = 11,
    Color = { 210, 210, 210 },
    CornerRadius = 4
  }

  -- Port row
  table.insert(graphics, {
    Type = "Label",
    Text = "Port",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Right",
    Position = { 22, 151 },
    Size = { 85, 20 }
  })

  layout["Port"] = {
    PrettyName = "Setup~Port",
    Style = "Text",
    Position = { 115, 149 },
    Size = { 100, 24 },
    FontSize = 11,
    Color = { 210, 210, 210 },
    CornerRadius = 4
  }

  -- Connection Type row
  table.insert(graphics, {
    Type = "Label",
    Text = "Protocol",
    Color = { 190, 190, 190 },
    Font = "Roboto",
    FontSize = 11,
    HTextAlign = "Right",
    Position = { 22, 187 },
    Size = { 85, 20 }
  })

  layout["Connection Type"] = {
    PrettyName = "Setup~Connection Type",
    Style = "ComboBox",
    Position = { 115, 185 },
    Size = { 120, 24 },
    FontSize = 11,
    Color = { 210, 210, 210 },
    CornerRadius = 4
  }

  -- Note label
  table.insert(graphics, {
    Type = "Label",
    Text = "Changes apply immediately and trigger a reconnect.",
    Color = { 140, 140, 140 },
    Font = "Roboto",
    FontSize = 10,
    HTextAlign = "Left",
    Position = { 22, 225 },
    Size = { 415, 18 }
  })

  -- ── Connection Status section ─────────────────────────────────────────────

  table.insert(graphics, {
    Type = "GroupBox",
    Text = "Connection Status",
    Fill = { 50, 50, 50 },
    Color = { 210, 210, 210 },
    StrokeColor = { 75, 75, 75 },
    StrokeWidth = 1,
    CornerRadius = 8,
    Font = "Roboto",
    FontSize = 11,
    Position = { 10, 265 },
    Size = { 440, 90 },
    ZOrder = -5
  })

  layout["Status"] = {
    PrettyName = "Setup~Connection Status",
    Position = { 22, 293 },
    Size = { 416, 40 }
  }

  -- ── Build version ────────────────────────────────────────────────────────

  table.insert(graphics, {
    Type = "Label",
    Text = "v" .. PluginInfo.BuildVersion,
    Color = { 100, 100, 100 },
    Font = "Roboto",
    FontSize = 10,
    HTextAlign = "Left",
    Position = { 14, 448 },
    Size = { 200, 16 }
  })

end
