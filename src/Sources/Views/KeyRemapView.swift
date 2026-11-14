import SwiftUI

struct KeyboardKey: Identifiable, Hashable {
    let id: Int
    let name: String
    let row: Int
    let widthUnits: CGFloat
    var currentMapping: String
    var fnMapping: String
}

struct KeyRemapView: View {
    @ObservedObject var device = RoninDeviceManager.shared
    @State private var activeLayer: Int = 0 // 0: Standard, 1: FN Layer
    @State private var selectedKeyId: Int = 0
    @State private var remapCategory: String = "Multimedia"

    @State private var keys: [KeyboardKey] = [
        // Row 0
        KeyboardKey(id: 0, name: "ESC", row: 0, widthUnits: 1.0, currentMapping: "ESC", fnMapping: "`"),
        KeyboardKey(id: 1, name: "F1", row: 0, widthUnits: 1.0, currentMapping: "F1", fnMapping: "Bright -"),
        KeyboardKey(id: 2, name: "F2", row: 0, widthUnits: 1.0, currentMapping: "F2", fnMapping: "Bright +"),
        KeyboardKey(id: 3, name: "F3", row: 0, widthUnits: 1.0, currentMapping: "F3", fnMapping: "Mission Ctrl"),
        KeyboardKey(id: 4, name: "F4", row: 0, widthUnits: 1.0, currentMapping: "F4", fnMapping: "Launchpad"),
        KeyboardKey(id: 5, name: "F5", row: 0, widthUnits: 1.0, currentMapping: "F5", fnMapping: "RGB Mode"),
        KeyboardKey(id: 6, name: "F6", row: 0, widthUnits: 1.0, currentMapping: "F6", fnMapping: "RGB Color"),
        KeyboardKey(id: 7, name: "F7", row: 0, widthUnits: 1.0, currentMapping: "F7", fnMapping: "Prev Track"),
        KeyboardKey(id: 8, name: "F8", row: 0, widthUnits: 1.0, currentMapping: "F8", fnMapping: "Play/Pause"),
        KeyboardKey(id: 9, name: "F9", row: 0, widthUnits: 1.0, currentMapping: "F9", fnMapping: "Next Track"),
        KeyboardKey(id: 10, name: "F10", row: 0, widthUnits: 1.0, currentMapping: "F10", fnMapping: "Mute"),
        KeyboardKey(id: 11, name: "F11", row: 0, widthUnits: 1.0, currentMapping: "F11", fnMapping: "Vol Down"),
        KeyboardKey(id: 12, name: "F12", row: 0, widthUnits: 1.0, currentMapping: "F12", fnMapping: "Vol Up"),
        KeyboardKey(id: 13, name: "DEL", row: 0, widthUnits: 1.0, currentMapping: "DEL", fnMapping: "Insert"),

        // Row 1
        KeyboardKey(id: 14, name: "~", row: 1, widthUnits: 1.0, currentMapping: "~", fnMapping: "~"),
        KeyboardKey(id: 15, name: "1", row: 1, widthUnits: 1.0, currentMapping: "1", fnMapping: "BT 1"),
        KeyboardKey(id: 16, name: "2", row: 1, widthUnits: 1.0, currentMapping: "2", fnMapping: "BT 2"),
        KeyboardKey(id: 17, name: "3", row: 1, widthUnits: 1.0, currentMapping: "3", fnMapping: "BT 3"),
        KeyboardKey(id: 18, name: "4", row: 1, widthUnits: 1.0, currentMapping: "4", fnMapping: "2.4G Mode"),
        KeyboardKey(id: 19, name: "5", row: 1, widthUnits: 1.0, currentMapping: "5", fnMapping: "Wired Mode"),
        KeyboardKey(id: 20, name: "6", row: 1, widthUnits: 1.0, currentMapping: "6", fnMapping: "6"),
        KeyboardKey(id: 21, name: "7", row: 1, widthUnits: 1.0, currentMapping: "7", fnMapping: "7"),
        KeyboardKey(id: 22, name: "8", row: 1, widthUnits: 1.0, currentMapping: "8", fnMapping: "8"),
        KeyboardKey(id: 23, name: "9", row: 1, widthUnits: 1.0, currentMapping: "9", fnMapping: "9"),
        KeyboardKey(id: 24, name: "0", row: 1, widthUnits: 1.0, currentMapping: "0", fnMapping: "0"),
        KeyboardKey(id: 25, name: "-", row: 1, widthUnits: 1.0, currentMapping: "-", fnMapping: "-"),
        KeyboardKey(id: 26, name: "+", row: 1, widthUnits: 1.0, currentMapping: "+", fnMapping: "+"),
        KeyboardKey(id: 27, name: "BACKSPACE", row: 1, widthUnits: 2.0, currentMapping: "BACKSPACE", fnMapping: "BACKSPACE"),

        // Row 2
        KeyboardKey(id: 28, name: "TAB", row: 2, widthUnits: 1.5, currentMapping: "TAB", fnMapping: "TAB"),
        KeyboardKey(id: 29, name: "Q", row: 2, widthUnits: 1.0, currentMapping: "Q", fnMapping: "Q"),
        KeyboardKey(id: 30, name: "W", row: 2, widthUnits: 1.0, currentMapping: "W", fnMapping: "W"),
        KeyboardKey(id: 31, name: "E", row: 2, widthUnits: 1.0, currentMapping: "E", fnMapping: "E"),
        KeyboardKey(id: 32, name: "R", row: 2, widthUnits: 1.0, currentMapping: "R", fnMapping: "R"),
        KeyboardKey(id: 33, name: "T", row: 2, widthUnits: 1.0, currentMapping: "T", fnMapping: "T"),
        KeyboardKey(id: 34, name: "Y", row: 2, widthUnits: 1.0, currentMapping: "Y", fnMapping: "Y"),
        KeyboardKey(id: 35, name: "U", row: 2, widthUnits: 1.0, currentMapping: "U", fnMapping: "U"),
        KeyboardKey(id: 36, name: "I", row: 2, widthUnits: 1.0, currentMapping: "I", fnMapping: "I"),
        KeyboardKey(id: 37, name: "O", row: 2, widthUnits: 1.0, currentMapping: "O", fnMapping: "O"),
        KeyboardKey(id: 38, name: "P", row: 2, widthUnits: 1.0, currentMapping: "P", fnMapping: "P"),
        KeyboardKey(id: 39, name: "[", row: 2, widthUnits: 1.0, currentMapping: "[", fnMapping: "["),
        KeyboardKey(id: 40, name: "]", row: 2, widthUnits: 1.0, currentMapping: "]", fnMapping: "]"),
        KeyboardKey(id: 41, name: "\\", row: 2, widthUnits: 1.5, currentMapping: "\\", fnMapping: "\\"),

        // Row 3
        KeyboardKey(id: 42, name: "CAPS", row: 3, widthUnits: 1.75, currentMapping: "CAPS", fnMapping: "CAPS"),
        KeyboardKey(id: 43, name: "A", row: 3, widthUnits: 1.0, currentMapping: "A", fnMapping: "A"),
        KeyboardKey(id: 44, name: "S", row: 3, widthUnits: 1.0, currentMapping: "S", fnMapping: "S"),
        KeyboardKey(id: 45, name: "D", row: 3, widthUnits: 1.0, currentMapping: "D", fnMapping: "D"),
        KeyboardKey(id: 46, name: "F", row: 3, widthUnits: 1.0, currentMapping: "F", fnMapping: "F"),
        KeyboardKey(id: 47, name: "G", row: 3, widthUnits: 1.0, currentMapping: "G", fnMapping: "G"),
        KeyboardKey(id: 48, name: "H", row: 3, widthUnits: 1.0, currentMapping: "H", fnMapping: "H"),
        KeyboardKey(id: 49, name: "J", row: 3, widthUnits: 1.0, currentMapping: "J", fnMapping: "J"),
        KeyboardKey(id: 50, name: "K", row: 3, widthUnits: 1.0, currentMapping: "K", fnMapping: "K"),
        KeyboardKey(id: 51, name: "L", row: 3, widthUnits: 1.0, currentMapping: "L", fnMapping: "L"),
        KeyboardKey(id: 52, name: ";", row: 3, widthUnits: 1.0, currentMapping: ";", fnMapping: ";"),
        KeyboardKey(id: 53, name: "'", row: 3, widthUnits: 1.0, currentMapping: "'", fnMapping: "'"),
        KeyboardKey(id: 54, name: "ENTER", row: 3, widthUnits: 2.25, currentMapping: "ENTER", fnMapping: "ENTER"),
        KeyboardKey(id: 55, name: "PGUP", row: 3, widthUnits: 1.0, currentMapping: "PGUP", fnMapping: "HOME"),

        // Row 4
        KeyboardKey(id: 56, name: "SHIFT", row: 4, widthUnits: 2.25, currentMapping: "SHIFT", fnMapping: "SHIFT"),
        KeyboardKey(id: 57, name: "Z", row: 4, widthUnits: 1.0, currentMapping: "Z", fnMapping: "Z"),
        KeyboardKey(id: 58, name: "X", row: 4, widthUnits: 1.0, currentMapping: "X", fnMapping: "X"),
        KeyboardKey(id: 59, name: "C", row: 4, widthUnits: 1.0, currentMapping: "C", fnMapping: "C"),
        KeyboardKey(id: 60, name: "V", row: 4, widthUnits: 1.0, currentMapping: "V", fnMapping: "V"),
        KeyboardKey(id: 61, name: "B", row: 4, widthUnits: 1.0, currentMapping: "B", fnMapping: "B"),
        KeyboardKey(id: 62, name: "N", row: 4, widthUnits: 1.0, currentMapping: "N", fnMapping: "N"),
        KeyboardKey(id: 63, name: "M", row: 4, widthUnits: 1.0, currentMapping: "M", fnMapping: "M"),
        KeyboardKey(id: 64, name: "<", row: 4, widthUnits: 1.0, currentMapping: "<", fnMapping: "<"),
        KeyboardKey(id: 65, name: ">", row: 4, widthUnits: 1.0, currentMapping: ">", fnMapping: ">"),
        KeyboardKey(id: 66, name: "?", row: 4, widthUnits: 1.0, currentMapping: "?", fnMapping: "?"),
        KeyboardKey(id: 67, name: "SHIFT", row: 4, widthUnits: 1.75, currentMapping: "SHIFT", fnMapping: "SHIFT"),
        KeyboardKey(id: 68, name: "▲", row: 4, widthUnits: 1.0, currentMapping: "UP", fnMapping: "Bright +"),
        KeyboardKey(id: 69, name: "PGDN", row: 4, widthUnits: 1.0, currentMapping: "PGDN", fnMapping: "END"),

        // Row 5
        KeyboardKey(id: 70, name: "CTRL", row: 5, widthUnits: 1.25, currentMapping: "CTRL", fnMapping: "CTRL"),
        KeyboardKey(id: 71, name: "WIN", row: 5, widthUnits: 1.25, currentMapping: "WIN", fnMapping: "WIN"),
        KeyboardKey(id: 72, name: "ALT", row: 5, widthUnits: 1.25, currentMapping: "ALT", fnMapping: "ALT"),
        KeyboardKey(id: 73, name: "SPACE", row: 5, widthUnits: 6.25, currentMapping: "SPACE", fnMapping: "SPACE"),
        KeyboardKey(id: 74, name: "ALT", row: 5, widthUnits: 1.25, currentMapping: "ALT", fnMapping: "ALT"),
        KeyboardKey(id: 75, name: "FN", row: 5, widthUnits: 1.25, currentMapping: "FN", fnMapping: "FN"),
        KeyboardKey(id: 76, name: "◄", row: 5, widthUnits: 1.0, currentMapping: "LEFT", fnMapping: "Speed -"),
        KeyboardKey(id: 77, name: "▼", row: 5, widthUnits: 1.0, currentMapping: "DOWN", fnMapping: "Bright -"),
        KeyboardKey(id: 78, name: "►", row: 5, widthUnits: 1.0, currentMapping: "RIGHT", fnMapping: "Speed +")
    ]

    var selectedKey: KeyboardKey? {
        keys.first(where: { $0.id == selectedKeyId })
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .center, spacing: 18) {
                // Header Bar with Layer Switcher (Centered, Fixed Max Width)
                headerView
                    .frame(maxWidth: 820)

                // 3D Tactile Keyboard Matrix Deck (Perfectly Centered)
                HStack {
                    Spacer(minLength: 0)
                    keyboardMatrixView
                        .drawingGroup()
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .center)

                // Remap Inspector Panel (Stable Fixed Max Width matching Deck, No Dynamic Jumping)
                inspectorView
                    .frame(maxWidth: 820)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 22)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SkeuoTheme.chassisDark)
    }

    // MARK: - Header & Layer Switcher
    private var headerView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.16, green: 0.17, blue: 0.20), location: 0.0),
                            .init(color: Color(red: 0.10, green: 0.11, blue: 0.13), location: 0.6),
                            .init(color: Color(red: 0.08, green: 0.09, blue: 0.10), location: 1.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                .shadow(color: .black.opacity(0.75), radius: 5, y: 3)

            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        SkeuoScrew(size: 8)
                        Text("MECHANICAL KEY MATRIX REMAPPER")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 1, y: 1)
                    }
                    Text("SELECT ANY KEY TO REPROGRAM HARDWARE MAPPING")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(.secondary)
                }

                Spacer()

                // Industrial Layer Switcher Buttons
                HStack(spacing: 4) {
                    layerButton(title: "STANDARD LAYER", layer: 0)
                    layerButton(title: "FN LAYER", layer: 1)
                }
                .padding(4)
                .background(Color.black.opacity(0.75))
                .cornerRadius(8)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }

    private func layerButton(title: String, layer: Int) -> some View {
        let isSelected = activeLayer == layer
        return Button(action: {
            withAnimation(.spring(response: 0.2)) { activeLayer = layer }
        }) {
            HStack(spacing: 6) {
                SkeuoLED(isOn: isSelected, color: layer == 0 ? SkeuoTheme.ledCyan : SkeuoTheme.ledAmber)
                Text(title)
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .foregroundColor(isSelected ? .white : .gray)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isSelected ? SkeuoTheme.pbtKeycapActiveTop : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Physical Sculpted Keyboard Matrix
    private var keyboardMatrixView: some View {
        ZStack {
            // CNC Milled Recessed Baseplate Tray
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
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2)
                )
                .shadow(color: .black.opacity(0.95), radius: 8, x: 0, y: 4)

            VStack(spacing: 5) {
                ForEach(0..<6) { row in
                    HStack(spacing: 5) {
                        ForEach(keys.filter { $0.row == row }) { k in
                            keyButton(k)
                        }
                    }
                }
            }
            .padding(14)
        }
    }

    private func keyButton(_ k: KeyboardKey) -> some View {
        let isSelected = selectedKeyId == k.id
        let label = (activeLayer == 0) ? k.currentMapping : k.fnMapping
        let btnWidth = CGFloat(k.widthUnits) * 40 + CGFloat(k.widthUnits - 1) * 5

        return Button(action: {
            SkeuoSoundEngine.shared.playKeyClick()
            selectedKeyId = k.id
        }) {
            ZStack {
                // Keycap Base / Deep Drop Shadow
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.black.opacity(0.95))
                    .offset(y: isSelected ? 1 : 3)

                // 3D Angled Skirt Profile
                RoundedRectangle(cornerRadius: 5)
                    .fill(
                        isSelected
                        ? LinearGradient(
                            stops: [
                                .init(color: Color(red: 0.28, green: 0.40, blue: 0.58), location: 0.0),
                                .init(color: Color(red: 0.12, green: 0.18, blue: 0.28), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        : LinearGradient(
                            stops: [
                                .init(color: Color(white: 0.26), location: 0.0),
                                .init(color: Color(white: 0.12), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                // Concave Top Dish
                RoundedRectangle(cornerRadius: 4.5)
                    .fill(
                        isSelected
                        ? LinearGradient(
                            stops: [
                                .init(color: Color(red: 0.20, green: 0.30, blue: 0.45), location: 0.0),
                                .init(color: Color(red: 0.10, green: 0.15, blue: 0.24), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        : LinearGradient(
                            stops: [
                                .init(color: Color(white: 0.22), location: 0.0),
                                .init(color: Color(white: 0.10), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .padding(2)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4.5)
                            .stroke(
                                isSelected ? SkeuoTheme.ledCyan : Color.white.opacity(0.18),
                                lineWidth: isSelected ? 1.8 : 0.8
                            )
                            .padding(2)
                    )
                    .shadow(color: isSelected ? SkeuoTheme.ledCyan.opacity(0.6) : .clear, radius: 4)

                // High-Visibility 3D Laser-Etched Legend
                Text(label)
                    .font(.system(size: k.widthUnits > 1.5 ? 9.5 : 11, weight: .black, design: .monospaced))
                    .foregroundColor(isSelected ? SkeuoTheme.ledCyan : Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .shadow(color: .black.opacity(0.95), radius: 1, x: 0, y: 1)
                    .shadow(color: isSelected ? SkeuoTheme.ledCyan.opacity(0.9) : .clear, radius: 3)
                    .padding(.horizontal, 3)
            }
            .frame(width: btnWidth, height: 36)
            .offset(y: isSelected ? 1.5 : 0)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Remap Inspector
    @ViewBuilder
    private var inspectorView: some View {
        if let sel = selectedKey {
            VStack(alignment: .leading, spacing: 14) {
                // Fixed Height & Width Target & Assignment Header Plate (No Resizing)
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(SkeuoTheme.chassisPlate)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                        .shadow(color: .black.opacity(0.75), radius: 5, y: 2)

                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("TARGET: [ \(sel.name) ] • LAYER: \(activeLayer == 0 ? "STANDARD" : "FN")")
                                .font(.system(size: 12.5, weight: .black, design: .monospaced))
                                .foregroundColor(SkeuoTheme.ledCyan)
                                .shadow(color: SkeuoTheme.ledCyan.opacity(0.6), radius: 3)
                                .lineLimit(1)
                            Text("ASSIGNED HARDWARE CODE: \(activeLayer == 0 ? sel.currentMapping : sel.fnMapping)")
                                .font(.system(size: 10.5, weight: .black, design: .monospaced))
                                .foregroundColor(.white.opacity(0.85))
                                .lineLimit(1)
                        }

                        Spacer(minLength: 12)

                        // Tactile Category Switcher (No Wrapping, Fixed Size)
                        HStack(spacing: 3) {
                            categoryTabButton(title: "MULTIMEDIA", tag: "Multimedia")
                            categoryTabButton(title: "SHORTCUTS", tag: "Shortcuts")
                            categoryTabButton(title: "SYSTEM", tag: "System")
                        }
                        .padding(3)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.black.opacity(0.85))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.12), lineWidth: 1))
                        )
                        .fixedSize()
                    }
                    .padding(.horizontal, 16)
                }
                .frame(height: 60)

                // Action Chips Grid with FIXED Rock-Solid 4-Column Layout (No Stutter or Pop)
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(SkeuoTheme.chassisPlate)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                        .shadow(color: .black.opacity(0.75), radius: 5, y: 2)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("AVAILABLE HARDWARE ASSIGNMENTS")
                            .font(.system(size: 10, weight: .black, design: .monospaced))
                            .foregroundColor(.secondary)

                        if remapCategory == "Multimedia" {
                            let mediaActions = ["MUTE", "VOL UP", "VOL DOWN", "PLAY/PAUSE", "NEXT TRACK", "PREV TRACK", "STOP", "BRIGHT +", "BRIGHT -", "CALCULATOR", "MAIL", "BROWSER"]
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                                ForEach(mediaActions, id: \.self) { act in
                                    tactileChip(title: act) { assignMapping(act) }
                                }
                            }
                        } else if remapCategory == "Shortcuts" {
                            let shortcuts = ["COPY (⌘C)", "PASTE (⌘V)", "CUT (⌘X)", "UNDO (⌘Z)", "SAVE (⌘S)", "SELECT ALL", "SCREENSHOT", "LOCK SCREEN", "DESKTOP", "FIND (⌘F)", "NEW (⌘N)", "CLOSE (⌘W)"]
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                                ForEach(shortcuts, id: \.self) { s in
                                    tactileChip(title: s) { assignMapping(s) }
                                }
                            }
                        } else {
                            let systemKeys = ["PRINT SCREEN", "SCROLL LOCK", "PAUSE/BREAK", "INSERT", "HOME", "END", "PAGE UP", "PAGE DOWN", "SLEEP", "WAKE", "POWER", "REFRESH"]
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                                ForEach(systemKeys, id: \.self) { s in
                                    tactileChip(title: s) { assignMapping(s) }
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
    }

    private func categoryTabButton(title: String, tag: String) -> some View {
        let isSelected = (remapCategory == tag)
        return Button(action: {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                remapCategory = tag
            }
        }) {
            Text(title)
                .font(.system(size: 10, weight: .black, design: .monospaced))
                .foregroundColor(isSelected ? .white : .gray)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    ZStack {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.95, green: 0.25, blue: 0.30), Color(red: 0.65, green: 0.10, blue: 0.15)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.35), lineWidth: 0.8))
                                .shadow(color: Color.red.opacity(0.5), radius: 3, y: 1)
                        } else {
                            Color.clear
                        }
                    }
                )
        }
        .buttonStyle(.plain)
    }

    private func tactileChip(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10, weight: .black, design: .monospaced))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(LinearGradient(
                            stops: [
                                .init(color: Color(white: 0.22), location: 0.0),
                                .init(color: Color(white: 0.12), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color.white.opacity(0.18), lineWidth: 1)
                        )
                )
                .shadow(color: .black.opacity(0.6), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }

    private func assignMapping(_ mapping: String) {
        SkeuoSoundEngine.shared.playSwitchThock()
        if let idx = keys.firstIndex(where: { $0.id == selectedKeyId }) {
            if activeLayer == 0 {
                keys[idx].currentMapping = mapping
            } else {
                keys[idx].fnMapping = mapping
            }
            // Send remap packet to hardware
            device.remapKey(index: selectedKeyId, layer: activeLayer, hidCode: 0)
        }
    }
}
