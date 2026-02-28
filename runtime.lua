--[[ Generic Display Controller — Runtime
  Supports: Samsung MDC, Sony Simple IP Control, LG RS232/IP, NEC External Control
  All setup (make, model, IP, port, protocol) is configured at runtime via Controls.
]]

--------------------
-- Builder Functions
--------------------

-- Samsung MDC binary frame builder
-- cmd:  command byte (0x11=power, 0x12=volume, 0x13=mute, 0x14=input)
-- data: table of byte values {}
function BuildSamsungCmd(cmd, data)
  local id  = 0x01
  local len = #data
  local chk = cmd + id + len
  for _, b in ipairs(data) do chk = chk + b end
  chk = chk & 0xFF
  local msg = string.char(0xAA, cmd, id, len)
  for _, b in ipairs(data) do msg = msg .. string.char(b) end
  return msg .. string.char(chk)
end

-- NEC External Control frame builder
-- msgGrp:   'A' = Set command, 'B' = Get command
-- dataHex:  ASCII hex string payload (e.g. "C2019E0001")
function BuildNECCmd(msgGrp, dataHex)
  local dest = 0x41  -- Monitor ID 1
  local src  = 0x30  -- PC
  local lenHex = string.format("%02X", #dataHex)
  -- Frame content (bytes between SOH and BCC)
  local content = string.char(0x30, dest, src, string.byte(msgGrp), 0x02)
                  .. lenHex .. dataHex
  -- BCC = XOR of all bytes in content (after SOH)
  local bcc = 0
  for i = 1, #content do bcc = bcc ~ string.byte(content, i) end
  return string.char(0x01) .. content .. string.char(bcc) .. string.char(0x03)
end

--------------------
-- Utilities --------
--------------------

function BytesToHex(str)
  return str:gsub(".", function(b)
    return string.format("%02X ", string.byte(b))
  end)
end

function DebugPrint(msg)
  if DebugEnabled then print("[GenDisp] " .. msg) end
end

--------------------
-- Device Library ---
--------------------
-- Each entry defines models, defaults, command builders, and a response parser.
-- To add a new make/model: add an entry here and update MakeList below.

DeviceLibrary = {

  ["Samsung"] = {
    models = { "QM Series", "QE Series", "QB Series", "QH Series" },
    defaultPort = "1515",
    defaultProtocol = "TCP",
    inputs = { "HDMI 1", "HDMI 2", "DisplayPort", "VGA" },
    inputMap    = { ["HDMI 1"] = 0x21, ["HDMI 2"] = 0x23, ["DisplayPort"] = 0x25, ["VGA"] = 0x14 },
    inputRevMap = { [0x21] = "HDMI 1", [0x23] = "HDMI 2", [0x25] = "DisplayPort", [0x14] = "VGA" },
    -- Protocol: Samsung MDC (Multiple Display Control), binary over TCP
    -- Response:  AA FF [ID] [LEN] [ACK=41h|NACK=4Eh] [CMD] [DATA...] [CHK]
    Cmds = function()
      return {
        PowerOn    = BuildSamsungCmd(0x11, {0x01}),
        PowerOff   = BuildSamsungCmd(0x11, {0x00}),
        PowerQuery = BuildSamsungCmd(0x11, {}),
        MuteOn     = BuildSamsungCmd(0x13, {0x01}),
        MuteOff    = BuildSamsungCmd(0x13, {0x00}),
        InputQuery = BuildSamsungCmd(0x14, {}),
        VolumeSet  = function(v) return BuildSamsungCmd(0x12, { math.floor(v) }) end,
        InputSet   = function(input, dev)
          local code = dev.inputMap[input]
          if code then return BuildSamsungCmd(0x14, { code }) end
        end,
      }
    end,
    ParseResponse = function(raw, dev)
      -- Minimum Samsung response is 6 bytes: AA FF ID LEN ACK CMD
      if #raw < 6 then return end
      if string.byte(raw, 1) ~= 0xAA or string.byte(raw, 2) ~= 0xFF then return end
      local ack = string.byte(raw, 5)
      local cmd = string.byte(raw, 6)
      if ack ~= 0x41 then
        DebugPrint("Samsung NACK, cmd=0x" .. string.format("%02X", cmd))
        return
      end
      local d = string.byte(raw, 7) or 0
      if     cmd == 0x11 then Controls["Power Status"].Boolean = (d == 0x01)
      elseif cmd == 0x14 then
        local label = dev.inputRevMap[d]
        if label then Controls["Input Status"].String = label end
      elseif cmd == 0x12 then Controls["Volume"].Value = d
      end
    end,
  },

  ["Sony"] = {
    models = { "FW Series", "BZ Series", "XG Series" },
    defaultPort = "20060",
    defaultProtocol = "TCP",
    inputs = { "HDMI 1", "HDMI 2", "DisplayPort", "VGA" },
    -- Protocol: Sony Simple IP Control (SIC) — ASCII over TCP
    -- Commands: *SE[CMD]=[VALUE]\r\n  |  Queries: *GE[CMD]\r\n
    -- Responses: *RG[CMD]=[VALUE]\r\n
    inputMap    = { ["HDMI 1"] = "1", ["HDMI 2"] = "2", ["DisplayPort"] = "3", ["VGA"] = "4" },
    inputRevMap = { ["1"] = "HDMI 1", ["2"] = "HDMI 2", ["3"] = "DisplayPort", ["4"] = "VGA" },
    Cmds = function()
      return {
        PowerOn    = "*SEPOWR=1\r\n",
        PowerOff   = "*SEPOWR=0\r\n",
        PowerQuery = "*GEPOWR\r\n",
        MuteOn     = "*SEMUTE=1\r\n",
        MuteOff    = "*SEMUTE=0\r\n",
        InputQuery = "*GEINPT\r\n",
        VolumeSet  = function(v) return string.format("*SEVOLU=%d\r\n", math.floor(v)) end,
        InputSet   = function(input, dev)
          local code = dev.inputMap[input]
          if code then return "*SEINPT=" .. code .. "\r\n" end
        end,
      }
    end,
    ParseResponse = function(raw, dev)
      for line in (raw .. "\n"):gmatch("([^\r\n]+)") do
        if #line >= 8 and line:sub(1, 3) == "*RG" then
          local cmd4 = line:sub(4, 7)
          local val  = line:match("=(.+)$")
          if val then
            if     cmd4 == "POWR" then Controls["Power Status"].Boolean = (val == "1")
            elseif cmd4 == "INPT" then
              local label = dev.inputRevMap[val]
              if label then Controls["Input Status"].String = label end
            elseif cmd4 == "VOLU" then
              local v = tonumber(val)
              if v then Controls["Volume"].Value = v end
            end
          end
        end
      end
    end,
  },

  ["LG"] = {
    models = { "UH Series", "UN Series", "UM Series", "UT Series" },
    defaultPort = "9761",
    defaultProtocol = "TCP",
    inputs = { "HDMI 1", "HDMI 2", "DisplayPort", "VGA" },
    -- Protocol: LG RS-232C over TCP — ASCII
    -- Command format: [CMD1][CMD2] [SET_ID] [DATA]\r
    -- Response:  [CMD1] [ID] OK[DATA]\r  or  [CMD1] [ID] NG\r
    -- Volume uses hex encoding (00–64 = 0–100 decimal)
    inputMap    = { ["HDMI 1"] = "90", ["HDMI 2"] = "91", ["DisplayPort"] = "c0", ["VGA"] = "70" },
    inputRevMap = { ["90"] = "HDMI 1", ["91"] = "HDMI 2", ["c0"] = "DisplayPort", ["70"] = "VGA" },
    Cmds = function()
      return {
        PowerOn    = "ka 01 01\r",
        PowerOff   = "ka 01 00\r",
        PowerQuery = "ka 01 FF\r",
        MuteOn     = "ke 01 01\r",
        MuteOff    = "ke 01 00\r",
        InputQuery = "xb 01 FF\r",
        VolumeSet  = function(v) return string.format("kf 01 %02x\r", math.floor(v)) end,
        InputSet   = function(input, dev)
          local code = dev.inputMap[input]
          if code then return "xb 01 " .. code .. "\r" end
        end,
      }
    end,
    ParseResponse = function(raw, dev)
      for line in (raw .. "\n"):gmatch("([^\r\n]+)") do
        -- Match: "[cmd1] [id] OK[data]" with optional trailing chars
        local cmd1, status, payload = line:match("^(%a) %x+ (%u%u)(%x*)")
        if cmd1 and status == "OK" then
          if     cmd1 == "a" then  -- power (ka)
            Controls["Power Status"].Boolean = (payload:sub(1, 2) == "01")
          elseif cmd1 == "b" then  -- input (xb)
            local code = payload:sub(1, 2):lower()
            local label = dev.inputRevMap[code]
            if label then Controls["Input Status"].String = label end
          elseif cmd1 == "f" then  -- volume (kf)
            local v = tonumber(payload:sub(1, 2), 16)
            if v then Controls["Volume"].Value = v end
          end
        end
      end
    end,
  },

  ["NEC"] = {
    models = { "C Series", "M Series", "P Series", "V Series", "X Series" },
    defaultPort = "7142",
    defaultProtocol = "TCP",
    inputs = { "HDMI 1", "HDMI 2", "DisplayPort", "VGA" },
    -- Protocol: NEC External Control Protocol — binary with ASCII-hex payload over TCP
    -- Frame: SOH(01h) 30h [Dest] [Src] [MsgGrp] STX(02h) [LenHiHex][LenLoHex] [DataHex...] [BCC] ETX(03h)
    -- Opcodes (verified against NEC Large Format Display SDK):
    --   019Eh = Power Save Mode  |  0060h = Input Select  |  0062h = Volume  |  008Dh = Audio Mute
    inputMap    = { ["HDMI 1"] = "0081", ["HDMI 2"] = "0082", ["DisplayPort"] = "00A9", ["VGA"] = "0011" },
    inputRevMap = { ["0081"] = "HDMI 1", ["0082"] = "HDMI 2", ["00A9"] = "DisplayPort", ["0011"] = "VGA" },
    Cmds = function()
      return {
        PowerOn    = BuildNECCmd("A", "C2019E0001"),   -- Set Power = ON (0001)
        PowerOff   = BuildNECCmd("A", "C2019E0004"),   -- Set Power = Standby (0004)
        PowerQuery = BuildNECCmd("B", "02019E"),        -- Get Power status
        MuteOn     = BuildNECCmd("A", "C2008D0001"),   -- Set Audio Mute = ON
        MuteOff    = BuildNECCmd("A", "C2008D0000"),   -- Set Audio Mute = OFF
        InputQuery = BuildNECCmd("B", "020060"),        -- Get Input
        VolumeSet  = function(v)
          return BuildNECCmd("A", string.format("C200620000%02X", math.floor(v)))
        end,
        InputSet   = function(input, dev)
          local code = dev.inputMap[input]
          if code then return BuildNECCmd("A", "C20060" .. code) end
        end,
      }
    end,
    ParseResponse = function(raw, dev)
      if #raw < 8 then return end
      if string.byte(raw, 1) ~= 0x01 then return end
      -- Find STX and ETX delimiters
      local stxPos = raw:find(string.char(0x02), 1, true)
      local etxPos = raw:find(string.char(0x03), 1, true)
      if not stxPos or not etxPos or etxPos <= stxPos + 2 then return end
      -- Skip 2 length bytes after STX, read the rest up to BCC
      local body = raw:sub(stxPos + 3, etxPos - 2)
      local msgType = body:sub(1, 2):upper()
      -- B4 = reply to Get | D4 = reply to Set
      if msgType == "B4" or msgType == "D4" then
        local opcode = body:sub(3, 6):upper()
        local value  = body:sub(#body - 3):upper()
        if     opcode == "019E" then Controls["Power Status"].Boolean = (value == "0001")
        elseif opcode == "0060" then
          local label = dev.inputRevMap[value]
          if label then Controls["Input Status"].String = label end
        elseif opcode == "0062" then
          local v = tonumber(value, 16)
          if v then Controls["Volume"].Value = v end
        end
      end
    end,
  },

}

-- Ordered make list (drives ComboBox order)
MakeList = { "Samsung", "Sony", "LG", "NEC" }

--------------------
-- Variables -------
--------------------

TCP           = nil
UDP           = nil
RxBuffer      = ""
IsConnected   = false
DebugEnabled  = false
PollTimer     = Timer.New()
HeartbeatTimer = Timer.New()
HeartbeatTimeout = 15  -- seconds; should be > Poll Interval

--------------------
-- Functions -------
--------------------

function GetActiveDev()
  return DeviceLibrary[Controls["Make"].String]
end

function GetActiveCmds()
  local dev = GetActiveDev()
  return dev and dev.Cmds() or nil
end

function ResetHeartbeat()
  HeartbeatTimer:Stop()
  HeartbeatTimer:Start(HeartbeatTimeout)
end

function SetStatus(code, msg)
  Controls["Status"].Value  = code
  Controls["Status"].String = msg
end

function Send(bytes)
  if not IsConnected then DebugPrint("Send skipped — not connected") ; return end
  local connType = Controls["Connection Type"].String
  DebugPrint("TX: " .. BytesToHex(bytes))
  if connType == "TCP" then
    local ok, err = pcall(function() TCP:Write(bytes) end)
    if not ok then print("TX Error: " .. tostring(err)) end
  elseif connType == "UDP" then
    local ip   = Controls["IP Address"].String
    local port = tonumber(Controls["Port"].String) or 0
    local ok, err = pcall(function() UDP:Send(ip, port, bytes) end)
    if not ok then print("TX Error: " .. tostring(err)) end
  end
end

function SendPowerOn()
  local cmds = GetActiveCmds()
  if cmds and cmds.PowerOn then Send(cmds.PowerOn) end
end

function SendPowerOff()
  local cmds = GetActiveCmds()
  if cmds and cmds.PowerOff then Send(cmds.PowerOff) end
end

function SendPowerToggle()
  if Controls["Power Status"].Boolean then SendPowerOff() else SendPowerOn() end
end

function SetVolume(val)
  local cmds = GetActiveCmds()
  if cmds and cmds.VolumeSet then Send(cmds.VolumeSet(val)) end
end

function SetMute(on)
  local cmds = GetActiveCmds()
  if on then
    if cmds and cmds.MuteOn  then Send(cmds.MuteOn)  end
  else
    if cmds and cmds.MuteOff then Send(cmds.MuteOff) end
  end
end

function SetInput(input)
  local dev  = GetActiveDev()
  local cmds = GetActiveCmds()
  if cmds and cmds.InputSet then
    local cmd = cmds.InputSet(input, dev)
    if cmd then Send(cmd) end
  end
end

function Poll()
  if not IsConnected then return end
  local cmds = GetActiveCmds()
  if not cmds then return end
  if cmds.PowerQuery then Send(cmds.PowerQuery) end
  if cmds.InputQuery then Send(cmds.InputQuery) end
end

function ProcessData(data)
  local dev = GetActiveDev()
  if dev and dev.ParseResponse then
    local ok, err = pcall(dev.ParseResponse, data, dev)
    if not ok then print("Parse Error: " .. tostring(err)) end
  end
  ResetHeartbeat()
end

function Disconnect()
  PollTimer:Stop()
  HeartbeatTimer:Stop()
  IsConnected = false
  if TCP ~= nil then pcall(function() TCP:Disconnect() end) end
  if UDP ~= nil then pcall(function() UDP:Close()       end) end
  TCP = nil
  UDP = nil
  SetStatus(2, "Disconnected")
  DebugPrint("Disconnected")
end

function Connect()
  local ip       = Controls["IP Address"].String
  local portStr  = Controls["Port"].String
  local port     = tonumber(portStr)
  local connType = Controls["Connection Type"].String
  local make     = Controls["Make"].String

  if ip == "" then
    SetStatus(1, "No IP address configured") ; return
  end
  if not port or port == 0 then
    SetStatus(1, "No port configured") ; return
  end
  if not DeviceLibrary[make] then
    SetStatus(1, "Select a valid Make") ; return
  end

  Disconnect()

  local autoReconnect = Properties["Auto Reconnect"].Value
  DebugPrint("Connecting " .. connType .. " → " .. ip .. ":" .. portStr)
  SetStatus(5, "Connecting to " .. make .. " @ " .. ip)

  if connType == "TCP" then
    TCP = TcpSocket.New()
    TCP.ReadTimeout      = 10
    TCP.WriteTimeout     = 5
    TCP.ReconnectTimeout = autoReconnect and 5 or 0

    TCP.Connected = function()
      IsConnected = true
      SetStatus(0, "Connected — " .. make .. " @ " .. ip .. ":" .. portStr)
      print("[GenDisp] Connected to " .. make .. " @ " .. ip .. ":" .. portStr)
      PollTimer:Start(Properties["Poll Interval"].Value)
      ResetHeartbeat()
      Poll()  -- immediate first poll
    end

    TCP.Reconnect = function()
      IsConnected = false
      SetStatus(1, "Reconnecting to " .. ip .. "...")
      DebugPrint("Reconnecting...")
    end

    TCP.Data = function()
      local chunk = TCP:Read(TCP.BufferLength)
      if chunk and #chunk > 0 then
        RxBuffer = RxBuffer .. chunk
        DebugPrint("RX: " .. BytesToHex(chunk))
        ProcessData(RxBuffer)
        RxBuffer = ""
      end
    end

    TCP.Closed = function()
      IsConnected = false
      PollTimer:Stop()
      HeartbeatTimer:Stop()
      SetStatus(2, "Connection closed")
      print("[GenDisp] Connection closed")
    end

    TCP.Error = function(sock, err)
      IsConnected = false
      PollTimer:Stop()
      HeartbeatTimer:Stop()
      SetStatus(2, "Error: " .. tostring(err))
      print("[GenDisp] Socket Error: " .. tostring(err))
    end

    TCP.Timeout = function()
      IsConnected = false
      PollTimer:Stop()
      SetStatus(1, "Connection timeout")
      print("[GenDisp] Socket Timeout")
    end

    local ok, err = pcall(function() TCP:Connect(ip, port) end)
    if not ok then
      SetStatus(2, "Connect failed: " .. tostring(err))
      print("[GenDisp] Connect Error: " .. tostring(err))
    end

  elseif connType == "UDP" then
    UDP = UdpSocket.New()

    UDP.EventHandler = function(sock, packet)
      DebugPrint("RX UDP " .. packet.Address .. ": " .. BytesToHex(packet.Data))
      ProcessData(packet.Data)
    end

    local ok, err = pcall(function() UDP:Open(nil, 0) end)
    if ok then
      IsConnected = true
      SetStatus(0, "UDP ready — " .. make .. " @ " .. ip .. ":" .. portStr)
      print("[GenDisp] UDP opened for " .. make .. " @ " .. ip)
      PollTimer:Start(Properties["Poll Interval"].Value)
    else
      SetStatus(2, "UDP failed: " .. tostring(err))
      print("[GenDisp] UDP Error: " .. tostring(err))
    end
  end
end

function UpdateModelList()
  local dev = GetActiveDev()
  if dev then
    Controls["Model"].Choices = dev.models
    if Controls["Model"].String == "" then
      Controls["Model"].String = dev.models[1]
    end
  else
    Controls["Model"].Choices = {}
    Controls["Model"].String  = ""
  end
end

function ApplyDeviceDefaults()
  local dev = GetActiveDev()
  if dev then
    Controls["Port"].String             = dev.defaultPort
    Controls["Connection Type"].String  = dev.defaultProtocol
    Controls["Input Select"].Choices    = dev.inputs
    Controls["Input Select"].String     = dev.inputs[1]
  end
end

--------------------
-- EventHandlers ---
--------------------

Controls["Make"].EventHandler = function(ctl)
  DebugPrint("Make → " .. ctl.String)
  UpdateModelList()
  ApplyDeviceDefaults()
  if Controls["IP Address"].String ~= "" then Connect() end
end

Controls["Model"].EventHandler = function(ctl)
  DebugPrint("Model → " .. ctl.String)
  if IsConnected then Connect() end
end

Controls["IP Address"].EventHandler = function(ctl)
  DebugPrint("IP Address → " .. ctl.String)
  if ctl.String ~= "" then Connect() end
end

Controls["Port"].EventHandler = function(ctl)
  DebugPrint("Port → " .. ctl.String)
  if Controls["IP Address"].String ~= "" then Connect() end
end

Controls["Connection Type"].EventHandler = function(ctl)
  DebugPrint("Connection Type → " .. ctl.String)
  if Controls["IP Address"].String ~= "" then Connect() end
end

Controls["Power On"].EventHandler = function(ctl)
  if ctl.Boolean then SendPowerOn() end
end

Controls["Power Off"].EventHandler = function(ctl)
  if ctl.Boolean then SendPowerOff() end
end

Controls["Power Toggle"].EventHandler = function(ctl)
  if ctl.Boolean then SendPowerToggle() end
end

Controls["Volume"].EventHandler = function(ctl)
  SetVolume(ctl.Value)
end

Controls["Mute"].EventHandler = function(ctl)
  SetMute(ctl.Boolean)
end

Controls["Input Select"].EventHandler = function(ctl)
  SetInput(ctl.String)
end

PollTimer.EventHandler = function()
  Poll()
end

HeartbeatTimer.EventHandler = function()
  print("[GenDisp] Heartbeat timeout — lost communication")
  SetStatus(2, "Heartbeat timeout — lost communication")
  IsConnected = false
  PollTimer:Stop()
  if Properties["Auto Reconnect"].Value then
    Timer.CallAfter(function() Connect() end, 3)
  end
end

-- Initialize --
DebugEnabled = Properties["Debug Print"].Value

Controls["Make"].Choices            = MakeList
Controls["Connection Type"].Choices = { "TCP", "UDP" }

if Controls["Make"].String == "" then
  Controls["Make"].String = MakeList[1]
end
if Controls["Connection Type"].String == "" then
  Controls["Connection Type"].String = "TCP"
end

UpdateModelList()
ApplyDeviceDefaults()
SetStatus(5, "Not connected — configure IP address to begin")
