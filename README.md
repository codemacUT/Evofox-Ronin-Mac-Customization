# EvoFox Ronin Mac Customizer ⚡️

A high-performance, native macOS companion application and hardware controller for the **EvoFox Ronin Wireless TKL Mechanical Keyboard** (powered by the **Shinetek SF09-157** microcontroller).

Built completely in native Swift and SwiftUI with a skeuomorphic aesthetic, real-time IOKit HID protocol communication, interactive per-key RGB canvas, key remapping, and low-latency menu bar integration.

---

## 📸 Architecture & Design

```
Ronin Software/
├── EvoFox Ronin.app/              # Pre-compiled, signed macOS Application Bundle
├── src/                           # Native macOS Swift source code
│   ├── Resources/                 # App icons, official logos, and mechanical switch audio assets
│   └── Sources/
│       ├── KeyboardBridge.swift   # IOKit HID driver, RF watchdog, battery engine & USB protocol
│       ├── ProfileManager.swift   # Hardware profiles & presets persistence engine
│       ├── SkeuoTheme.swift       # 3D skeuomorphic design system, faders, knobs, LEDs & screws
│       ├── SkeuoAudio.swift       # Low-latency tactile audio feedback engine
│       ├── ContentView.swift      # Master navigation shell, telemetry badges & tab controller
│       ├── main.swift             # App lifecycle, NSMenu status bar accessory & brightness slider
│       └── Views/
│           ├── LightingView.swift           # Per-key painter canvas & 21 RGB hardware modules
│           ├── KeyRemapView.swift           # Mechanical key remapping & layer management
│           ├── KeyTesterView.swift          # Live keymatrix tester with sound feedback
│           ├── MacrosView.swift             # Hardware macro sequencer & recording
│           ├── SettingsView.swift           # Sleep timeout, FN lock & polling rate controls
│           └── DisconnectedStandbyView.swift # 3D radar docking bay for standby / disconnect
├── docs/
│   ├── images/                    # Visual assets and branding
│   └── protocol-references/       # Shinetek SF09 protocol dumps, layout JSONs, and web chunks
├── tools/
│   └── diagnostics/               # C source tools for USB HID probing & packet telemetry
└── scripts/
    ├── build.sh                   # Native build & codesigning automation script
    └── run.sh                     # Launch runner
```

---

## 🚀 Key Features

### 1. 🎛️ 3D Skeuomorphic Studio Deck
- CNC-milled aluminum chassis, brushed steel bevels, recessed tactile toggle buttons, milled screws, and glowing neon domed LEDs.
- Haptic mechanical audio feedback with realistic thock, blue switch, and tactile key sounds using low-latency CoreAudio.

### 2. 🔋 Precision Battery Telemetry Engine
- Direct ADC hardware sampling reading true battery percentage over 2.4G wireless.
- Intelligent POST register gate to avoid premature 100% false readings.
- Live RF watchdog heartbeat that immediately tracks when the physical keyboard is powered off or disconnected.

### 3. 🎨 Per-Key RGB Studio & 21 Hardware Effects
- **Per-Key Custom Matrix**: Interactive mechanical layout canvas allowing per-key color customization, auto-sync, and hardware duty-cycle brightness scaling.
- **21 Hardware Lighting Modes**: Direct firmware access to Flow, Starry, Ripple, Laser, Spectrum, Kaleidoscope, Constant, Breath, Cross Flow, Float, Snow, Jianghua, Snake, Tornado, Impact, Rain, Windmill, Sine, Horse, Cross, and Custom.
- **Hardware Profiles & Presets**: Includes built-in presets (`WASD FPS Gamer`, `Cyberpunk Neon`, `Late Night Stealth`, `Factory Default`) and allows creating, saving, exporting, and importing custom profiles.

### 4. ⌨️ Full Key Remapping & Keymatrix Tester
- Remap any physical key on Layer 1 and Layer 2 directly via USB output reports.
- Comprehensive Key Tester with visual actuation matrix, sound isolation, and macOS system alert suppression.

### 5. ⚡ Performance & Hardware Configuration
- Configure Sleep timers (2m/30m, 15m/40m, 30m/60m, or Never).
- FN layer switch modes (Momentary hold vs. Toggle).
- Factory hardware reset directly over USB pipe.

### 6. 🍏 Native macOS Menu Bar Accessory
- Real-time battery status and wireless link health in the macOS menu bar.
- Direct 5-level stepped brightness slider.
- Quick profile switcher and favorite curated RGB lighting shortcuts.
- Fully supports standard `⌘Q` global shortcut to quit.

---

## 🛠️ Hardware & Protocol Specs

- **Microcontroller**: Shinetek SF09-157
- **Vendor ID (VID)**: `0x1A2C`
- **Product ID (PID)**:
  - `0x8FF0`: 2.4G Wireless Dongle
  - `0xA157`: USB Wired Connection
- **HID Usage Page**: Vendor Defined `0xFF02`, Usage `0x0002` (64-byte Output / Input Report Pipe)
- **Protocol Framing**: Output reports prefixed with `0xAA 0x55 0xCC 0x33` followed by command opcode and payload.

---

## 📦 Building and Running

### Prerequisites
- macOS 13.0 (Ventura) or later
- Apple Silicon (M1/M2/M3/M4) or Intel Mac with Swift command-line tools installed.

### Quick Build & Run
Run the build script from the repository root:
```bash
./scripts/build.sh
./scripts/run.sh
```

---

## 📜 License
Private & Proprietary — Developed for EvoFox Ronin Mechanical Keyboards.
