# Generic Display Controller

A multi-brand commercial display plugin for Q-SYS that dynamically loads the correct command set and connection parameters at runtime based on the selected make and model.

## Supported Brands

| Make    | Protocol              | Default Port | Connection |
|---------|-----------------------|-------------|------------|
| Samsung | MDC (binary)          | 1515        | TCP        |
| Sony    | Simple IP Control     | 20060       | TCP        |
| LG      | RS-232C over IP       | 9761        | TCP        |
| NEC     | External Control      | 7142        | TCP        |

## Properties

| Property       | Type    | Default | Description                                           |
|----------------|---------|---------|-------------------------------------------------------|
| Poll Interval  | Integer | 5       | How often (seconds) to poll power and input status   |
| Auto Reconnect | Boolean | true    | Automatically reconnect if the connection drops       |
| Debug Print    | Boolean | false   | Print TX/RX/state messages to the Q-SYS log          |

## Pages

### Control Page
Operator-facing controls for day-to-day use.

| Control       | Type     | Description                                  |
|---------------|----------|----------------------------------------------|
| Power On      | Button   | Send power-on command                        |
| Power Off     | Button   | Send power-off/standby command               |
| Power Toggle  | Button   | Toggle power (based on last known state)     |
| Power Status  | LED      | Green = on, Red = off/unknown                |
| Volume        | Fader    | Set display volume (0–100)                   |
| Mute          | Button   | Toggle audio mute                            |
| Input Select  | ComboBox | Choose active input (HDMI 1, HDMI 2, DP, VGA)|
| Input Status  | Text     | Shows currently confirmed active input       |

### Setup Page
Installer configuration. All changes take effect immediately and trigger a reconnect.

| Control         | Type     | Description                                         |
|-----------------|----------|-----------------------------------------------------|
| Make            | ComboBox | Display manufacturer (Samsung, Sony, LG, NEC)       |
| Model           | ComboBox | Model series (auto-populated from Make selection)   |
| IP Address      | Text     | Display's IP address                                |
| Port            | Text     | TCP/UDP port (auto-filled from Make; editable)      |
| Protocol        | ComboBox | TCP or UDP                                          |
| Connection Status | Status | Shows OK / Fault / Connecting state                |

## Setup Instructions

1. Drag the plugin into your Q-SYS Designer schematic.
2. Open the plugin and navigate to the **Setup** page.
3. Select the display **Make** — the Model list, Port, and Protocol will auto-populate.
4. Select the specific **Model** series if relevant (currently used for display purposes; all models within a make use the same protocol).
5. Enter the display's **IP Address**.
6. Confirm or adjust the **Port** if the display uses a non-default port.
7. Select **TCP** or **UDP** as needed. Most displays require TCP.
8. The plugin connects automatically. The **Connection Status** indicator will turn green on success.
9. Navigate to the **Control** page to operate the display.

## Protocol Notes

### Samsung MDC
Binary protocol. Commands are framed as: `AA [CMD] [ID] [LEN] [DATA...] [CHK]`. The plugin sends to monitor ID 1. Responses are parsed for power and input feedback.

### Sony Simple IP Control (SIC)
ASCII protocol. Commands follow the pattern `*SE[CMD]=[VALUE]\r\n` and queries use `*GE[CMD]\r\n`. Responses are `*RG[CMD]=[VALUE]\r\n`. Port 20060 is standard for BRAVIA commercial displays (FW, BZ series).

### LG RS-232C over IP
ASCII protocol. Commands follow the pattern `[CMD1][CMD2] [ID] [DATA]\r`. Volume uses hexadecimal encoding (0x00–0x64 = 0–100). Port 9761 is standard.

### NEC External Control
Binary protocol with ASCII-hex encoded payload. Commands are framed with SOH/STX/ETX delimiters and a BCC checksum. Operates on port 7142. NEC opcode references:
- `019E` = Power Save Mode
- `0060` = Input Select
- `0062` = Volume
- `008D` = Audio Mute

> **Note:** NEC opcodes may vary slightly between product families (C, M, P, V, X series). Verify against the specific display's External Control manual if commands do not respond as expected.

## Expanding the Plugin

To add a new make or model:

1. Open `runtime.lua` and add a new entry to the `DeviceLibrary` table following the existing pattern.
2. Define `models`, `defaultPort`, `defaultProtocol`, `inputs`, `inputMap`, `inputRevMap`, `Cmds()`, and `ParseResponse()`.
3. Add the new make name to the `MakeList` array.
4. Recompile the plugin with `python compile.py plugins/Generic-Display/`.
