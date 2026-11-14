import SwiftUI

public struct CustomKeyItem: Identifiable, Hashable, Codable {
    public let id: Int // Hardware index
    public let name: String
    public let row: Int
    public let widthUnits: CGFloat
    public var r: UInt8
    public var g: UInt8
    public var b: UInt8

    public init(id: Int, name: String, row: Int, widthUnits: CGFloat, r: UInt8, g: UInt8, b: UInt8) {
        self.id = id
        self.name = name
        self.row = row
        self.widthUnits = widthUnits
        self.r = r
        self.g = g
        self.b = b
    }

    public var color: Color {
        Color(red: Double(r) / 255.0, green: Double(g) / 255.0, blue: Double(b) / 255.0)
    }

    public static func defaultKeysList() -> [CustomKeyItem] {
        return [
            // Row 0
            CustomKeyItem(id: 15, name: "ESC", row: 0, widthUnits: 1.0, r: 255, g: 0, b: 0),
            CustomKeyItem(id: 14, name: "F1", row: 0, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 13, name: "F2", row: 0, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 12, name: "F3", row: 0, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 11, name: "F4", row: 0, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 10, name: "F5", row: 0, widthUnits: 1.0, r: 0, g: 100, b: 255),
            CustomKeyItem(id: 9, name: "F6", row: 0, widthUnits: 1.0, r: 0, g: 100, b: 255),
            CustomKeyItem(id: 8, name: "F7", row: 0, widthUnits: 1.0, r: 0, g: 100, b: 255),
            CustomKeyItem(id: 7, name: "F8", row: 0, widthUnits: 1.0, r: 0, g: 100, b: 255),
            CustomKeyItem(id: 6, name: "F9", row: 0, widthUnits: 1.0, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 5, name: "F10", row: 0, widthUnits: 1.0, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 4, name: "F11", row: 0, widthUnits: 1.0, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 3, name: "F12", row: 0, widthUnits: 1.0, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 43, name: "DEL", row: 0, widthUnits: 1.0, r: 255, g: 0, b: 0),

            // Row 1
            CustomKeyItem(id: 16, name: "~", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 17, name: "1", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 18, name: "2", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 19, name: "3", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 20, name: "4", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 21, name: "5", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 22, name: "6", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 23, name: "7", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 24, name: "8", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 25, name: "9", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 26, name: "0", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 27, name: "-", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 28, name: "+", row: 1, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 29, name: "BACKSPACE", row: 1, widthUnits: 2.0, r: 255, g: 0, b: 0),

            // Row 2
            CustomKeyItem(id: 57, name: "TAB", row: 2, widthUnits: 1.5, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 56, name: "Q", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 55, name: "W", row: 2, widthUnits: 1.0, r: 255, g: 0, b: 0),
            CustomKeyItem(id: 54, name: "E", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 53, name: "R", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 52, name: "T", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 51, name: "Y", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 50, name: "U", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 49, name: "I", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 48, name: "O", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 47, name: "P", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 46, name: "[", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 45, name: "]", row: 2, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 44, name: "\\", row: 2, widthUnits: 1.5, r: 0, g: 220, b: 255),

            // Row 3
            CustomKeyItem(id: 58, name: "CAPS", row: 3, widthUnits: 1.75, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 59, name: "A", row: 3, widthUnits: 1.0, r: 255, g: 0, b: 0),
            CustomKeyItem(id: 60, name: "S", row: 3, widthUnits: 1.0, r: 255, g: 0, b: 0),
            CustomKeyItem(id: 61, name: "D", row: 3, widthUnits: 1.0, r: 255, g: 0, b: 0),
            CustomKeyItem(id: 62, name: "F", row: 3, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 63, name: "G", row: 3, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 64, name: "H", row: 3, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 65, name: "J", row: 3, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 66, name: "K", row: 3, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 67, name: "L", row: 3, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 68, name: ";", row: 3, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 69, name: "'", row: 3, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 70, name: "ENTER", row: 3, widthUnits: 2.25, r: 255, g: 0, b: 0),
            CustomKeyItem(id: 32, name: "PGUP", row: 3, widthUnits: 1.0, r: 0, g: 100, b: 255),

            // Row 4
            CustomKeyItem(id: 90, name: "SHIFT", row: 4, widthUnits: 2.25, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 89, name: "Z", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 88, name: "X", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 87, name: "C", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 86, name: "V", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 85, name: "B", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 84, name: "N", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 83, name: "M", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 82, name: "<", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 81, name: ">", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 80, name: "?", row: 4, widthUnits: 1.0, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 79, name: "SHIFT", row: 4, widthUnits: 1.75, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 78, name: "▲", row: 4, widthUnits: 1.0, r: 255, g: 220, b: 0),
            CustomKeyItem(id: 41, name: "PGDN", row: 4, widthUnits: 1.0, r: 0, g: 100, b: 255),

            // Row 5
            CustomKeyItem(id: 91, name: "CTRL", row: 5, widthUnits: 1.25, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 92, name: "WIN", row: 5, widthUnits: 1.25, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 93, name: "ALT", row: 5, widthUnits: 1.25, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 94, name: "SPACE", row: 5, widthUnits: 6.25, r: 0, g: 220, b: 255),
            CustomKeyItem(id: 95, name: "ALT", row: 5, widthUnits: 1.25, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 97, name: "FN", row: 5, widthUnits: 1.25, r: 200, g: 0, b: 255),
            CustomKeyItem(id: 99, name: "◄", row: 5, widthUnits: 1.0, r: 255, g: 220, b: 0),
            CustomKeyItem(id: 100, name: "▼", row: 5, widthUnits: 1.0, r: 255, g: 220, b: 0),
            CustomKeyItem(id: 101, name: "►", row: 5, widthUnits: 1.0, r: 255, g: 220, b: 0)
        ]
    }

    public static func wasdGamerKeysList() -> [CustomKeyItem] {
        let base = defaultKeysList()
        let redKeys: Set<String> = ["W", "A", "S", "D", "▲", "▼", "◄", "►"]
        return base.map { item in
            var updated = item
            if redKeys.contains(item.name) {
                updated.r = 255
                updated.g = 0
                updated.b = 0
            } else {
                // Pure deep blue under tactile color capsules (0, 0, 255)
                updated.r = 0
                updated.g = 0
                updated.b = 255
            }
            return updated
        }
    }
}

struct LightingView: View {
    @ObservedObject var device = RoninDeviceManager.shared
    @ObservedObject var profileManager = ProfileManager.shared

    // Custom per-key lighting state
    @State private var isCustomMode: Bool = false
    @State private var selectedKeyId: Int? = 15 // Default to ESC key selected
    @State private var paintR: UInt8 = 255
    @State private var paintG: UInt8 = 0
    @State private var paintB: UInt8 = 0
    @State private var hasUnsavedCustomChanges: Bool = false
    @State private var autoSyncWorkItem: DispatchWorkItem? = nil
    @State private var showSaveProfileSheet: Bool = false
    @State private var saveProfileName: String = "WASD FPS Gamer"

    var paintColor: Color {
        Color(red: Double(paintR) / 255.0, green: Double(paintG) / 255.0, blue: Double(paintB) / 255.0)
    }

    @State private var customKeys: [CustomKeyItem] = []

    let columns = [
        GridItem(.adaptive(minimum: 155, maximum: 200), spacing: 14)
    ]

    var currentEffect: LightingEffect {
        allLightingEffects.first(where: { $0.id == device.currentEffectId }) ?? allLightingEffects[0]
    }

    var activeColor: Color {
        if isCustomMode {
            return paintColor
        }
        if device.selectedPreset == 8 {
            return device.customColor
        }
        if device.selectedPreset == 7 {
            return Color(red: 1.0, green: 0.3, blue: 0.6)
        }
        return colorPresets.first(where: { $0.id == device.selectedPreset })?.color ?? device.customColor
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                // Header Plate
                headerPlate
                    .frame(maxWidth: .infinity)

                // Hardware Profiles & Presets Bar (Always visible in-app)
                profilesAndPresetsBar
                    .frame(maxWidth: .infinity)

                // 3D Sculpted Backlight Matrix & Per-Key Painter Canvas
                keyboardPreviewCanvas
                    .frame(maxWidth: .infinity)

                // Physical Stepped Faders with dynamically matching activeColor / Rainbow Mixture
                HStack(spacing: 16) {
                    SkeuoFader(
                        label: "BACKLIGHT BRIGHTNESS",
                        icon: "sun.max.fill",
                        value: $device.brightness,
                        range: 1...5,
                        accentColor: activeColor,
                        isRainbow: (!isCustomMode && device.selectedPreset == 7),
                        hueShift: 0.0
                    ) {
                        if device.autoApply {
                            if isCustomMode {
                                applyPerKeyLightingToHardware()
                            } else {
                                device.applyLighting()
                            }
                        }
                    }

                    SkeuoFader(
                        label: "ANIMATION FREQUENCY",
                        icon: "gauge.with.needle.fill",
                        value: $device.speed,
                        range: 1...5,
                        accentColor: activeColor,
                        isRainbow: (!isCustomMode && device.selectedPreset == 7),
                        hueShift: 0.35
                    ) {
                        if device.autoApply && !isCustomMode { device.applyLighting() }
                    }
                }
                .frame(maxWidth: .infinity)

                // Tactile Color Capsules & Presets
                colorPaletteSection
                    .frame(maxWidth: .infinity)

                // 21 Hardware Effect Module Tiles
                effectModulesGrid
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 22)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(SkeuoTheme.chassisDark)
        .onAppear {
            loadSavedCustomKeys()
            if let p = profileManager.profiles.first(where: { $0.name == profileManager.activeProfileName }) {
                if let keys = p.customKeys, !keys.isEmpty {
                    self.customKeys = keys
                    self.isCustomMode = true
                } else if p.effectId == 23 || p.name == "WASD FPS Gamer" {
                    self.customKeys = CustomKeyItem.wasdGamerKeysList()
                    self.isCustomMode = true
                } else {
                    self.isCustomMode = false
                }
            } else if device.currentEffectId == 23 || profileManager.activeProfileName == "WASD FPS Gamer" {
                isCustomMode = true
            }
        }
        .onReceive(profileManager.$activeProfileName) { newProfileName in
            if let p = profileManager.profiles.first(where: { $0.name == newProfileName }) {
                if let keys = p.customKeys, !keys.isEmpty {
                    self.customKeys = keys
                    self.isCustomMode = true
                } else if p.effectId == 23 || p.name == "WASD FPS Gamer" {
                    self.customKeys = CustomKeyItem.wasdGamerKeysList()
                    self.isCustomMode = true
                } else {
                    self.isCustomMode = false
                }
            }
        }
        .onReceive(device.$currentEffectId) { newEffectId in
            if newEffectId == 23 {
                self.isCustomMode = true
            } else if newEffectId > 0 && newEffectId != 23 {
                self.isCustomMode = false
            }
        }
        .onChange(of: device.autoApply) { autoApply in
            if autoApply {
                if isCustomMode {
                    applyPerKeyLightingToHardware()
                    hasUnsavedCustomChanges = false
                } else {
                    device.applyLighting()
                }
            }
        }
        .sheet(isPresented: $showSaveProfileSheet) {
            saveProfileSheetView
        }
    }

    // MARK: - Header Plate
    private var headerPlate: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.16, green: 0.17, blue: 0.20), location: 0.0),
                            .init(color: Color(red: 0.10, green: 0.11, blue: 0.13), location: 0.5),
                            .init(color: Color(red: 0.08, green: 0.09, blue: 0.11), location: 1.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2)
                )
                .shadow(color: .black.opacity(0.85), radius: 6, x: 0, y: 3)

            VStack {
                HStack {
                    SkeuoScrew(size: 8)
                    Spacer()
                    SkeuoScrew(size: 8)
                }
                Spacer()
                HStack {
                    SkeuoScrew(size: 8)
                    Spacer()
                    SkeuoScrew(size: 8)
                }
            }
            .padding(7)

            HStack(alignment: .center, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        SkeuoLED(isOn: device.isConnected, color: SkeuoTheme.ledCyan)
                        Text("EVOFOX RONIN // RGB ILLUMINATION STUDIO")
                            .font(.system(size: 13.5, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 2, y: 1)
                    }
                    Text(isCustomMode ? "MODE: PER-KEY CUSTOM PALETTE [INDIVIDUAL LED ASSIGNMENT]" : "ACTIVE ENGINE: \(currentEffect.name.uppercased()) • PRESET #\(device.selectedPreset)")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundColor(activeColor)
                        .shadow(color: activeColor.opacity(0.6), radius: 3)
                }

                Spacer()

                // Auto-Apply Toggle
                SkeuoToggle(isOn: $device.autoApply, label: "AUTO-SYNC")

                // Push To Hardware Action Button
                Button(action: {
                    if isCustomMode {
                        applyPerKeyLightingToHardware()
                    } else {
                        device.applyLighting()
                    }
                }) {
                    HStack(spacing: 7) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 12))
                        Text(isCustomMode ? "WRITE PER-KEY" : "WRITE FIRMWARE")
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(LinearGradient(
                                    colors: [Color(red: 0.95, green: 0.15, blue: 0.15), Color(red: 0.55, green: 0.05, blue: 0.05)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ))
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.white.opacity(0.4), lineWidth: 1)
                        }
                    )
                    .shadow(color: Color.red.opacity(0.55), radius: 5, x: 0, y: 2)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
    }

    // MARK: - 3D Sculpted Backlight Matrix & Per-Key Painter Canvas
    private var keyboardPreviewCanvas: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.04, green: 0.045, blue: 0.055), location: 0.0),
                            .init(color: Color(red: 0.02, green: 0.025, blue: 0.03), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                .shadow(color: .black.opacity(0.95), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 8) {
                            SkeuoLED(isOn: isCustomMode, color: isCustomMode ? SkeuoTheme.ledAmber : SkeuoTheme.ledCyan)
                            Text(isCustomMode ? "PER-KEY CUSTOM LIGHTING STUDIO" : "HARDWARE BACKLIGHT SILHOUETTE")
                                .font(.system(size: 12, weight: .black, design: .monospaced))
                                .foregroundColor(.white)
                                .shadow(color: .black, radius: 1, y: 1)
                        }
                        Text(isCustomMode ? "Select key & pick color, or click to paint directly. Auto-sync or Apply to write." : "Real-time mechanical backlight simulation.")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.secondary)
                    }

                    Spacer()
                }

                // 3D Sculpted Mechanical Key Matrix (Centered & GPU Hardware Rasterized)
                HStack {
                    Spacer(minLength: 0)
                    VStack(spacing: 5) {
                        ForEach(0..<6) { row in
                            HStack(spacing: 5) {
                                ForEach(customKeys.filter { $0.row == row }) { key in
                                    keyPainterButton(key)
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(
                        ZStack {
                            // CNC Milled Sandblasted Aluminum Switch Plate
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    LinearGradient(
                                        stops: [
                                            .init(color: Color(red: 0.08, green: 0.09, blue: 0.11), location: 0.0),
                                            .init(color: Color(red: 0.04, green: 0.045, blue: 0.055), location: 1.0)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2)
                        }
                    )
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .drawingGroup()

                // Quick Tools Bar for Per-Key Mode
                if isCustomMode {
                    HStack(spacing: 10) {
                        Text("QUICK TOOLS:")
                            .font(.system(size: 10, weight: .black, design: .monospaced))
                            .foregroundColor(.secondary)

                        quickToolButton(title: "PAINT ALL KEYS") {
                            for i in customKeys.indices {
                                customKeys[i].r = paintR
                                customKeys[i].g = paintG
                                customKeys[i].b = paintB
                            }
                            onCustomKeysModified()
                        }

                        quickToolButton(title: "WASD GAMER") {
                            if let wasdProfile = profileManager.profiles.first(where: { $0.name == "WASD FPS Gamer" || $0.name == "WASD Gamer" }) {
                                selectAndApplyProfile(wasdProfile)
                            } else {
                                self.customKeys = CustomKeyItem.wasdGamerKeysList()
                                onCustomKeysModified()
                            }
                        }

                        quickToolButton(title: "CLEAR ALL") {
                            for i in customKeys.indices {
                                customKeys[i].r = 0
                                customKeys[i].g = 0
                                customKeys[i].b = 0
                            }
                            onCustomKeysModified()
                        }

                        Spacer()

                        // Save As Profile Button
                        Button(action: {
                            SkeuoSoundEngine.shared.playSwitchThock()
                            saveProfileName = ProfileManager.shared.activeProfileName.isEmpty ? "WASD FPS Gamer" : ProfileManager.shared.activeProfileName
                            showSaveProfileSheet = true
                        }) {
                            HStack(spacing: 5) {
                                Image(systemName: "square.and.arrow.down.fill")
                                    .font(.system(size: 10, weight: .bold))
                                Text("SAVE RGB PROFILE")
                                    .font(.system(size: 10, weight: .black, design: .monospaced))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(LinearGradient(colors: [Color(red: 0.15, green: 0.35, blue: 0.50), Color(red: 0.08, green: 0.20, blue: 0.32)], startPoint: .top, endPoint: .bottom))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(SkeuoTheme.ledCyan.opacity(0.8), lineWidth: 1)
                                    )
                            )
                            .shadow(color: SkeuoTheme.ledCyan.opacity(0.4), radius: 3)
                        }
                        .buttonStyle(.plain)

                        // Apply Button with Dynamic State
                        Button(action: {
                            applyPerKeyLightingToHardware()
                        }) {
                            HStack(spacing: 6) {
                                SkeuoLED(isOn: hasUnsavedCustomChanges, color: hasUnsavedCustomChanges ? SkeuoTheme.ledAmber : SkeuoTheme.ledGreen)
                                Text(hasUnsavedCustomChanges ? "APPLY TO KEYBOARD *" : "KEYBOARD SYNCED")
                                    .font(.system(size: 10, weight: .black, design: .monospaced))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(
                                        hasUnsavedCustomChanges
                                        ? LinearGradient(colors: [Color.orange, Color(red: 0.7, green: 0.3, blue: 0.0)], startPoint: .top, endPoint: .bottom)
                                        : LinearGradient(colors: [Color(white: 0.22), Color(white: 0.14)], startPoint: .top, endPoint: .bottom)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(hasUnsavedCustomChanges ? Color.yellow : Color.white.opacity(0.15), lineWidth: 1)
                                    )
                            )
                            .shadow(color: hasUnsavedCustomChanges ? Color.orange.opacity(0.6) : .clear, radius: 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(18)
        }
    }

    // Authentic diagonal mechanical RGB rainbow wave spectrum for keycaps
    private func rainbowColorForKey(_ key: CustomKeyItem) -> Color {
        let rowKeys = customKeys.filter { $0.row == key.row }
        let colIndex = rowKeys.firstIndex(where: { $0.id == key.id }) ?? 0
        let totalInRow = max(1, rowKeys.count - 1)
        let xFrac = Double(colIndex) / Double(totalInRow)
        let yFrac = Double(key.row) / 5.0 * 0.15
        let hue = (xFrac + yFrac).truncatingRemainder(dividingBy: 1.0) * 0.88
        return Color(hue: hue, saturation: 0.95, brightness: 1.0)
    }

    // 3D Sculpted Keycap Button with Actuation and Lighting Depth
    private func keyPainterButton(_ key: CustomKeyItem) -> some View {
        let keyColor: Color = {
            if isCustomMode {
                return key.color
            } else if device.selectedPreset == 7 {
                return rainbowColorForKey(key)
            } else {
                return activeColor
            }
        }()
        let isSelected = isCustomMode && (selectedKeyId == key.id)
        let btnWidth = CGFloat(key.widthUnits) * 40 + CGFloat(key.widthUnits - 1) * 5

        return Button(action: {
            if isCustomMode {
                SkeuoSoundEngine.shared.playKeyClick()
                selectedKeyId = key.id
                if let idx = customKeys.firstIndex(where: { $0.id == key.id }) {
                    customKeys[idx].r = paintR
                    customKeys[idx].g = paintG
                    customKeys[idx].b = paintB
                    onCustomKeysModified()
                }
            }
        }) {
            ZStack {
                // 3D Cast Shadow onto Switch Plate
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.black.opacity(0.95))
                    .offset(y: isSelected ? 1 : 3)

                // 3D Angled Keycap Skirt Profile
                RoundedRectangle(cornerRadius: 5)
                    .fill(
                        LinearGradient(
                            stops: [
                                .init(color: Color(white: 0.28), location: 0.0),
                                .init(color: Color(white: 0.16), location: 0.7),
                                .init(color: Color(white: 0.09), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                // Spherical Inset Concave Dish
                RoundedRectangle(cornerRadius: 4.5)
                    .fill(
                        LinearGradient(
                            stops: [
                                .init(color: Color(white: 0.23), location: 0.0),
                                .init(color: Color(white: 0.14), location: 0.6),
                                .init(color: Color(white: 0.09), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .padding(2)

                // Sub-surface Neon RGB Backlight Glow (Switch Housing spill)
                let brFactor = Double(device.brightness) / 5.0
                if device.currentEffectId != 21 {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(keyColor.opacity(0.08 + 0.38 * brFactor))
                        .padding(2)
                }

                // Top Sculpted Dish Highlight Bevel & Selection Rim
                RoundedRectangle(cornerRadius: 4.5)
                    .stroke(
                        isSelected
                        ? Color.yellow
                        : (device.currentEffectId == 21 ? Color.white.opacity(0.12) : keyColor.opacity(0.25 + 0.70 * brFactor)),
                        lineWidth: isSelected ? 2.0 : 1.0
                    )
                    .padding(2)

                // High-Visibility 3D Laser-etched Legend (Crisp White with Backlight Depth)
                Text(key.name)
                    .font(.system(size: key.widthUnits > 1.5 ? 9.5 : 11, weight: .black, design: .monospaced))
                    .foregroundColor(device.currentEffectId == 21 ? .gray : Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .shadow(color: .black.opacity(0.95), radius: 1, x: 0, y: 1)
                    .padding(.horizontal, 2)
            }
            .frame(width: btnWidth, height: 36)
            .offset(y: isSelected ? 1.5 : 0)
        }
        .buttonStyle(.plain)
    }

    private func quickToolButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 9, weight: .heavy, design: .monospaced))
                .foregroundColor(.white.opacity(0.9))
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 5)
                        .fill(LinearGradient(colors: [Color(white: 0.22), Color(white: 0.14)], startPoint: .top, endPoint: .bottom))
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.white.opacity(0.15), lineWidth: 1))
                )
                .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Color Palette Presets
    private var colorPaletteSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("TACTILE COLOR CAPSULES", systemImage: "swatchpalette.fill")
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .foregroundColor(.white.opacity(0.95))
                Spacer()
                ColorPicker("CUSTOM PALETTE", selection: $device.customColor, supportsOpacity: false)
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .onChange(of: device.customColor) { newColor in
                        device.selectedPreset = 8
                        updatePaintFromColor(newColor)
                        if isCustomMode {
                            // If user is selecting color in custom mode, color the selected key!
                            applyColorToSelectedKey()
                        } else if device.autoApply {
                            device.applyLighting()
                        }
                    }
            }

            HStack(spacing: 8) {
                ForEach(colorPresets) { preset in
                    let isSelected = device.selectedPreset == preset.id
                    SkeuoJewelCapsule(
                        isSelected: isSelected,
                        color: preset.color,
                        label: preset.name,
                        isRainbow: (preset.id == 7)
                    ) {
                        device.selectedPreset = preset.id
                        paintR = preset.r
                        paintG = preset.g
                        paintB = preset.b
                        if isCustomMode {
                            applyColorToSelectedKey()
                        } else if device.autoApply {
                            device.applyLighting()
                        }
                    }
                }

                // Dedicated 9th Capsule: User's Custom Picked Color!
                let isCustomActive = (device.selectedPreset == 8)
                SkeuoJewelCapsule(
                    isSelected: isCustomActive,
                    color: device.customColor,
                    label: "CUSTOM"
                ) {
                    device.selectedPreset = 8
                    updatePaintFromColor(device.customColor)
                    if isCustomMode {
                        applyColorToSelectedKey()
                    } else if device.autoApply {
                        device.applyLighting()
                    }
                }
            }
        }
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(SkeuoTheme.chassisPlate)
                RoundedRectangle(cornerRadius: 12)
                    .stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2)
            }
            .shadow(color: .black.opacity(0.75), radius: 5, y: 3)
        )
    }

    private func applyColorToSelectedKey() {
        if let selId = selectedKeyId, let idx = customKeys.firstIndex(where: { $0.id == selId }) {
            customKeys[idx].r = paintR
            customKeys[idx].g = paintG
            customKeys[idx].b = paintB
            onCustomKeysModified()
        } else {
            // No key selected, but user picked a new brush color
            if !device.autoApply {
                hasUnsavedCustomChanges = true
            }
        }
    }

    private func updatePaintFromColor(_ c: Color) {
        if let srgb = NSColor(c).usingColorSpace(.deviceRGB) {
            paintR = UInt8(max(0, min(255, Int(round(srgb.redComponent * 255)))))
            paintG = UInt8(max(0, min(255, Int(round(srgb.greenComponent * 255)))))
            paintB = UInt8(max(0, min(255, Int(round(srgb.blueComponent * 255)))))
        }
    }

    // MARK: - 21 Hardware Effect Module Tiles
    private var effectModulesGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("HARDWARE EFFECT MODULES", systemImage: "cpu.fill")
                    .font(.system(size: 13, weight: .black, design: .monospaced))
                    .foregroundColor(.white.opacity(0.95))
                Spacer()
                Text("21 INTEGRATED MODES")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.secondary)
            }

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(allLightingEffects) { effect in
                    let isSelected = device.currentEffectId == effect.id

                    Button(action: {
                        device.currentEffectId = effect.id
                        if effect.id == 23 {
                            switchToCustomMode()
                            profileManager.activeProfileName = "WASD FPS Gamer"
                        } else {
                            isCustomMode = false
                            profileManager.syncWithHardware(mode: effect.id, preset: device.selectedPreset, brightness: device.brightness, speed: device.speed)
                        }
                        if device.autoApply && effect.id != 23 { device.applyLighting() }
                    }) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Image(systemName: effect.icon)
                                    .font(.system(size: 16))
                                    .foregroundColor(isSelected ? activeColor : .white.opacity(0.75))
                                    .shadow(color: isSelected ? activeColor.opacity(0.85) : .clear, radius: 4)

                                Spacer()

                                SkeuoLED(isOn: isSelected, color: activeColor)
                            }

                            Text(effect.name.uppercased())
                                .font(.system(size: 12, weight: .black, design: .monospaced))
                                .foregroundColor(isSelected ? .white : .white.opacity(0.9))

                            Text(effect.description)
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
                                        isSelected
                                        ? LinearGradient(
                                            stops: [
                                                .init(color: SkeuoTheme.pbtActiveDishTop, location: 0.0),
                                                .init(color: SkeuoTheme.pbtActiveDishBottom, location: 1.0)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                        : LinearGradient(
                                            stops: [
                                                .init(color: SkeuoTheme.pbtKeycapDishTop, location: 0.0),
                                                .init(color: SkeuoTheme.pbtKeycapDishBottom, location: 1.0)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )

                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(
                                        isSelected ? activeColor : Color.white.opacity(0.12),
                                        lineWidth: isSelected ? 1.6 : 1.0
                                    )
                            }
                        )
                        .shadow(
                            color: isSelected ? activeColor.opacity(0.4) : .black.opacity(0.6),
                            radius: isSelected ? 5 : 2,
                            y: isSelected ? 1 : 2
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // Switch to Custom Mode and Auto-Load / Auto-Sync
    private func switchToCustomMode() {
        isCustomMode = true
        loadSavedCustomKeys()
        if device.autoApply {
            applyPerKeyLightingToHardware()
            hasUnsavedCustomChanges = false
        } else {
            hasUnsavedCustomChanges = true
        }
    }

    // Called whenever user modifies keys in Custom Mode
    private func onCustomKeysModified() {
        saveCustomKeys()
        if device.autoApply {
            hasUnsavedCustomChanges = false
            autoSyncWorkItem?.cancel()
            let work = DispatchWorkItem { [self] in
                applyPerKeyLightingToHardware()
            }
            autoSyncWorkItem = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: work)
        } else {
            hasUnsavedCustomChanges = true
        }
    }

    // MARK: - Hardware Profiles & Presets Bar
    private var profilesAndPresetsBar: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.14, green: 0.15, blue: 0.18), location: 0.0),
                            .init(color: Color(red: 0.09, green: 0.10, blue: 0.12), location: 0.5),
                            .init(color: Color(red: 0.07, green: 0.08, blue: 0.09), location: 1.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                .shadow(color: .black.opacity(0.7), radius: 4, y: 2)

            VStack(alignment: .leading, spacing: 10) {
                // Header row
                HStack(spacing: 8) {
                    SkeuoLED(isOn: true, color: SkeuoTheme.ledCyan)
                    Text("HARDWARE PROFILES & PRESETS")
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .foregroundColor(.white)

                    Text("// INSTANT PROFILE SWITCHER")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(.secondary)

                    Spacer()

                    // Active Profile Badge
                    HStack(spacing: 5) {
                        Text("ACTIVE:")
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .foregroundColor(.secondary)
                        Text(profileManager.activeProfileName.uppercased())
                            .font(.system(size: 9, weight: .black, design: .monospaced))
                            .foregroundColor(SkeuoTheme.ledCyan)
                            .shadow(color: SkeuoTheme.ledCyan.opacity(0.6), radius: 3)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.black.opacity(0.6))
                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(SkeuoTheme.ledCyan.opacity(0.4), lineWidth: 0.8))
                    )

                    // Save Current As Profile Button
                    Button(action: {
                        SkeuoSoundEngine.shared.playSwitchThock()
                        saveProfileName = profileManager.activeProfileName.isEmpty ? "WASD FPS Gamer" : profileManager.activeProfileName
                        showSaveProfileSheet = true
                    }) {
                        HStack(spacing: 5) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 10, weight: .bold))
                            Text("SAVE AS PROFILE")
                                .font(.system(size: 9, weight: .black, design: .monospaced))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 5)
                                .fill(LinearGradient(colors: [Color(red: 0.15, green: 0.35, blue: 0.50), Color(red: 0.08, green: 0.20, blue: 0.32)], startPoint: .top, endPoint: .bottom))
                                .overlay(RoundedRectangle(cornerRadius: 5).stroke(SkeuoTheme.ledCyan.opacity(0.7), lineWidth: 0.8))
                        )
                        .shadow(color: SkeuoTheme.ledCyan.opacity(0.3), radius: 2)
                    }
                    .buttonStyle(.plain)
                }

                // Horizontal Scrollable Profile Cards
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(profileManager.profiles) { p in
                            let isActive = (profileManager.activeProfileName == p.name)
                            profileCardButton(profile: p, isActive: isActive)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .padding(12)
        }
    }

    private func profileCardButton(profile: RoninProfile, isActive: Bool) -> some View {
        Button(action: {
            selectAndApplyProfile(profile)
        }) {
            HStack(spacing: 8) {
                // LED indicator
                SkeuoLED(isOn: isActive, color: isActive ? SkeuoTheme.ledCyan : Color.gray.opacity(0.3))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(profile.name.uppercased())
                            .font(.system(size: 10, weight: .black, design: .monospaced))
                            .foregroundColor(isActive ? .white : Color(white: 0.75))

                        if isActive {
                            Text("ACTIVE")
                                .font(.system(size: 7.5, weight: .black, design: .monospaced))
                                .foregroundColor(SkeuoTheme.ledCyan)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Capsule().fill(SkeuoTheme.ledCyan.opacity(0.2)))
                        }
                    }

                    // Subtitle / Specs
                    let specText: String = {
                        if profile.name == "WASD FPS Gamer" || profile.effectId == 23 {
                            return "PER-KEY RGB MATRIX • CUSTOM"
                        }
                        let effId = (profile.name == "Factory Default" && isActive) ? device.currentEffectId : profile.effectId
                        let prst = (profile.name == "Factory Default" && isActive) ? device.selectedPreset : profile.preset
                        let effectName = allLightingEffects.first(where: { $0.id == effId })?.name.uppercased() ?? "EFFECT #\(effId)"
                        let presetName = (prst == 7) ? "RAINBOW" : (colorPresets.first(where: { $0.id == prst })?.name.uppercased() ?? "COLOR")
                        return "\(effectName) • \(presetName)"
                    }()

                    Text(specText)
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(.secondary)
                }

                // Optional delete button for user-created custom profiles (not factory default ones)
                let isFactory = ["Factory Default", "Cyberpunk Neon", "WASD FPS Gamer", "Late Night Stealth"].contains(profile.name)
                if !isFactory {
                    Button(action: {
                        SkeuoSoundEngine.shared.playSwitchThock()
                        profileManager.deleteProfile(named: profile.name)
                    }) {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 8))
                            .foregroundColor(.gray.opacity(0.6))
                            .padding(4)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(
                            isActive
                            ? LinearGradient(colors: [Color(red: 0.12, green: 0.22, blue: 0.32), Color(red: 0.06, green: 0.12, blue: 0.18)], startPoint: .top, endPoint: .bottom)
                            : LinearGradient(colors: [Color(white: 0.12), Color(white: 0.08)], startPoint: .top, endPoint: .bottom)
                        )
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(
                            isActive ? SkeuoTheme.ledCyan.opacity(0.8) : Color.white.opacity(0.1),
                            lineWidth: isActive ? 1.2 : 0.8
                        )
                }
            )
            .shadow(color: isActive ? SkeuoTheme.ledCyan.opacity(0.35) : .black.opacity(0.4), radius: isActive ? 4 : 2, y: 1)
        }
        .buttonStyle(.plain)
    }

    private func selectAndApplyProfile(_ p: RoninProfile) {
        SkeuoSoundEngine.shared.playSwitchThock()
        profileManager.activeProfileName = p.name

        if p.name == "WASD FPS Gamer" || p.effectId == 23 {
            // Check if profile has customKeys
            if let keys = p.customKeys, !keys.isEmpty {
                self.customKeys = keys
            } else if let savedP = profileManager.profiles.first(where: { $0.name == p.name }),
                      let keys = savedP.customKeys, !keys.isEmpty {
                self.customKeys = keys
            } else {
                self.customKeys = CustomKeyItem.wasdGamerKeysList()
            }
            self.isCustomMode = true
            saveCustomKeys()
        } else {
            self.isCustomMode = false
        }

        profileManager.applyProfile(p, device: device)
        hasUnsavedCustomChanges = false
    }

    // Transmit per-key RGB to physical keyboard
    private func applyPerKeyLightingToHardware() {
        var keyColorMap: [Int: (r: UInt8, g: UInt8, b: UInt8)] = [:]
        for item in customKeys {
            keyColorMap[item.id] = (item.r, item.g, item.b)
        }
        device.applyCustomPerKeyLighting(keyColors: keyColorMap)
        hasUnsavedCustomChanges = false
    }

    // MARK: - Persistence
    private func saveCustomKeys() {
        if let data = try? JSONEncoder().encode(customKeys) {
            UserDefaults.standard.set(data, forKey: "ronin_saved_custom_keys")
        }
    }

    private func loadSavedCustomKeys() {
        // If active profile has custom keys, use them!
        if let activeP = profileManager.profiles.first(where: { $0.name == profileManager.activeProfileName }),
           let keys = activeP.customKeys, keys.count == 79 {
            self.customKeys = keys
            saveCustomKeys()
            return
        }

        if let data = UserDefaults.standard.data(forKey: "ronin_saved_custom_keys"),
           let saved = try? JSONDecoder().decode([CustomKeyItem].self, from: data),
           saved.count == 79 {
            self.customKeys = saved
            return
        }
        // Fallback to default layout if no saved data, and persist it immediately
        self.customKeys = CustomKeyItem.defaultKeysList()
        saveCustomKeys()
    }

    // MARK: - Save Profile Sheet Modal
    private var saveProfileSheetView: some View {
        ZStack {
            SkeuoTheme.chassisDark
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                HStack {
                    SkeuoLED(isOn: true, color: SkeuoTheme.ledCyan)
                    Text("SAVE CUSTOM RGB LIGHTING PROFILE")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { showSaveProfileSheet = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                    }
                    .buttonStyle(.plain)
                }

                Text("Save your exact customized per-key color assignments. This profile is immediately persisted and available under 'Profiles & Presets' in the menu bar for quick one-click hardware activation.")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineSpacing(2)

                // Existing Profile Chips to Overwrite with 1 click
                VStack(alignment: .leading, spacing: 6) {
                    Text("OVERWRITE EXISTING PROFILE OR TYPE NEW NAME:")
                        .font(.system(size: 9, weight: .heavy, design: .monospaced))
                        .foregroundColor(.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(ProfileManager.shared.profiles) { p in
                                let isSelected = (saveProfileName == p.name)
                                Button(action: {
                                    SkeuoSoundEngine.shared.playSwitchThock()
                                    saveProfileName = p.name
                                }) {
                                    HStack(spacing: 4) {
                                        if isSelected {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 8, weight: .black))
                                        }
                                        Text(p.name)
                                            .font(.system(size: 9.5, weight: .black, design: .monospaced))
                                    }
                                    .foregroundColor(isSelected ? .white : .gray)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(
                                        RoundedRectangle(cornerRadius: 5)
                                            .fill(isSelected ? SkeuoTheme.ledCyan.opacity(0.3) : Color.black.opacity(0.5))
                                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(isSelected ? SkeuoTheme.ledCyan : Color.white.opacity(0.1), lineWidth: 1))
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                // Text Field for Profile Name
                HStack(spacing: 8) {
                    Image(systemName: "pencil")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(SkeuoTheme.ledCyan)
                    TextField("Profile Name", text: $saveProfileName)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.black.opacity(0.6))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.2), lineWidth: 1))
                )

                HStack(spacing: 12) {
                    Button(action: {
                        showSaveProfileSheet = false
                    }) {
                        Text("CANCEL")
                            .font(.system(size: 10.5, weight: .black, design: .monospaced))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.08)))
                    }
                    .buttonStyle(.plain)

                    Button(action: {
                        let trimmed = saveProfileName.trimmingCharacters(in: .whitespacesAndNewlines)
                        let targetName = trimmed.isEmpty ? "WASD FPS Gamer" : trimmed

                        // Save profile to ProfileManager with exact customKeys
                        let keysToSave = self.isCustomMode ? self.customKeys : nil
                        profileManager.saveCurrentAsProfile(name: targetName, device: device, customKeys: keysToSave)
                        profileManager.activeProfileName = targetName
                        saveCustomKeys()
                        if self.isCustomMode {
                            applyPerKeyLightingToHardware()
                        } else {
                            device.applyLighting()
                        }
                        showSaveProfileSheet = false
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                            Text("SAVE & FLASH TO KEYBOARD")
                        }
                        .font(.system(size: 10.5, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(LinearGradient(colors: [SkeuoTheme.ledCyan.opacity(0.8), Color.blue], startPoint: .top, endPoint: .bottom))
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.3), lineWidth: 1))
                        )
                        .shadow(color: SkeuoTheme.ledCyan.opacity(0.5), radius: 4)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(22)
            .frame(width: 440)
        }
    }
}
