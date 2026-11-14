import SwiftUI
import AppKit

struct KeyTesterItem: Identifiable, Hashable {
    let id: Int // 0..78
    let winName: String
    let macName: String
    let row: Int
    let widthUnits: CGFloat
    let macKeyCode: UInt16
    
    init(id: Int, name: String, row: Int, widthUnits: CGFloat, macKeyCode: UInt16) {
        self.id = id
        self.winName = name
        self.macName = name
        self.row = row
        self.widthUnits = widthUnits
        self.macKeyCode = macKeyCode
    }
    
    init(id: Int, winName: String, macName: String, row: Int, widthUnits: CGFloat, macKeyCode: UInt16) {
        self.id = id
        self.winName = winName
        self.macName = macName
        self.row = row
        self.widthUnits = widthUnits
        self.macKeyCode = macKeyCode
    }
    
    func name(isMac: Bool) -> String {
        return isMac ? macName : winName
    }
}

struct KeyLogEntry: Identifiable {
    let id = UUID()
    let name: String
    let code: UInt16
    let durationMs: Int
    let timestamp: Date = Date()
}

struct KeyTesterView: View {
    @ObservedObject var soundEngine = SkeuoSoundEngine.shared
    @AppStorage("testerIsMacMode") private var isMacMode: Bool = true
    
    // State of key actuation
    @State private var pressedKeyCodes: Set<UInt16> = []
    @State private var testedKeyCodes: Set<UInt16> = []
    @State private var keyPressTimes: [UInt16: Date] = [:]
    
    // Telemetry stats
    @State private var lastTestedKeyName: String = "--"
    @State private var lastTestedKeyCode: UInt16 = 0
    @State private var lastDurationMs: Int = 0
    @State private var eventLogs: [KeyLogEntry] = []
    
    @State private var eventMonitor: Any? = nil
    
    // 79-Key EvoFox Ronin TKL Matrix with macOS KeyCodes & Dynamic OS Legends
    let keys: [KeyTesterItem] = [
        // Row 0
        KeyTesterItem(id: 0, name: "ESC", row: 0, widthUnits: 1.0, macKeyCode: 53),
        KeyTesterItem(id: 1, name: "F1", row: 0, widthUnits: 1.0, macKeyCode: 122),
        KeyTesterItem(id: 2, name: "F2", row: 0, widthUnits: 1.0, macKeyCode: 120),
        KeyTesterItem(id: 3, name: "F3", row: 0, widthUnits: 1.0, macKeyCode: 99),
        KeyTesterItem(id: 4, name: "F4", row: 0, widthUnits: 1.0, macKeyCode: 118),
        KeyTesterItem(id: 5, name: "F5", row: 0, widthUnits: 1.0, macKeyCode: 96),
        KeyTesterItem(id: 6, name: "F6", row: 0, widthUnits: 1.0, macKeyCode: 97),
        KeyTesterItem(id: 7, name: "F7", row: 0, widthUnits: 1.0, macKeyCode: 98),
        KeyTesterItem(id: 8, name: "F8", row: 0, widthUnits: 1.0, macKeyCode: 100),
        KeyTesterItem(id: 9, name: "F9", row: 0, widthUnits: 1.0, macKeyCode: 101),
        KeyTesterItem(id: 10, name: "F10", row: 0, widthUnits: 1.0, macKeyCode: 109),
        KeyTesterItem(id: 11, name: "F11", row: 0, widthUnits: 1.0, macKeyCode: 103),
        KeyTesterItem(id: 12, name: "F12", row: 0, widthUnits: 1.0, macKeyCode: 111),
        KeyTesterItem(id: 13, winName: "DEL", macName: "⌦ DEL", row: 0, widthUnits: 1.0, macKeyCode: 117),

        // Row 1
        KeyTesterItem(id: 14, name: "~", row: 1, widthUnits: 1.0, macKeyCode: 50),
        KeyTesterItem(id: 15, name: "1", row: 1, widthUnits: 1.0, macKeyCode: 18),
        KeyTesterItem(id: 16, name: "2", row: 1, widthUnits: 1.0, macKeyCode: 19),
        KeyTesterItem(id: 17, name: "3", row: 1, widthUnits: 1.0, macKeyCode: 20),
        KeyTesterItem(id: 18, name: "4", row: 1, widthUnits: 1.0, macKeyCode: 21),
        KeyTesterItem(id: 19, name: "5", row: 1, widthUnits: 1.0, macKeyCode: 23),
        KeyTesterItem(id: 20, name: "6", row: 1, widthUnits: 1.0, macKeyCode: 22),
        KeyTesterItem(id: 21, name: "7", row: 1, widthUnits: 1.0, macKeyCode: 26),
        KeyTesterItem(id: 22, name: "8", row: 1, widthUnits: 1.0, macKeyCode: 28),
        KeyTesterItem(id: 23, name: "9", row: 1, widthUnits: 1.0, macKeyCode: 25),
        KeyTesterItem(id: 24, name: "0", row: 1, widthUnits: 1.0, macKeyCode: 29),
        KeyTesterItem(id: 25, name: "-", row: 1, widthUnits: 1.0, macKeyCode: 27),
        KeyTesterItem(id: 26, name: "+", row: 1, widthUnits: 1.0, macKeyCode: 24),
        KeyTesterItem(id: 27, winName: "BACKSPACE", macName: "⌫ DELETE", row: 1, widthUnits: 2.0, macKeyCode: 51),

        // Row 2
        KeyTesterItem(id: 28, name: "TAB", row: 2, widthUnits: 1.5, macKeyCode: 48),
        KeyTesterItem(id: 29, name: "Q", row: 2, widthUnits: 1.0, macKeyCode: 12),
        KeyTesterItem(id: 30, name: "W", row: 2, widthUnits: 1.0, macKeyCode: 13),
        KeyTesterItem(id: 31, name: "E", row: 2, widthUnits: 1.0, macKeyCode: 14),
        KeyTesterItem(id: 32, name: "R", row: 2, widthUnits: 1.0, macKeyCode: 15),
        KeyTesterItem(id: 33, name: "T", row: 2, widthUnits: 1.0, macKeyCode: 17),
        KeyTesterItem(id: 34, name: "Y", row: 2, widthUnits: 1.0, macKeyCode: 16),
        KeyTesterItem(id: 35, name: "U", row: 2, widthUnits: 1.0, macKeyCode: 32),
        KeyTesterItem(id: 36, name: "I", row: 2, widthUnits: 1.0, macKeyCode: 34),
        KeyTesterItem(id: 37, name: "O", row: 2, widthUnits: 1.0, macKeyCode: 31),
        KeyTesterItem(id: 38, name: "P", row: 2, widthUnits: 1.0, macKeyCode: 35),
        KeyTesterItem(id: 39, name: "[", row: 2, widthUnits: 1.0, macKeyCode: 33),
        KeyTesterItem(id: 40, name: "]", row: 2, widthUnits: 1.0, macKeyCode: 30),
        KeyTesterItem(id: 41, name: "\\", row: 2, widthUnits: 1.5, macKeyCode: 42),

        // Row 3
        KeyTesterItem(id: 42, winName: "CAPS", macName: "⇪ CAPS", row: 3, widthUnits: 1.75, macKeyCode: 57),
        KeyTesterItem(id: 43, name: "A", row: 3, widthUnits: 1.0, macKeyCode: 0),
        KeyTesterItem(id: 44, name: "S", row: 3, widthUnits: 1.0, macKeyCode: 1),
        KeyTesterItem(id: 45, name: "D", row: 3, widthUnits: 1.0, macKeyCode: 2),
        KeyTesterItem(id: 46, name: "F", row: 3, widthUnits: 1.0, macKeyCode: 3),
        KeyTesterItem(id: 47, name: "G", row: 3, widthUnits: 1.0, macKeyCode: 5),
        KeyTesterItem(id: 48, name: "H", row: 3, widthUnits: 1.0, macKeyCode: 4),
        KeyTesterItem(id: 49, name: "J", row: 3, widthUnits: 1.0, macKeyCode: 38),
        KeyTesterItem(id: 50, name: "K", row: 3, widthUnits: 1.0, macKeyCode: 40),
        KeyTesterItem(id: 51, name: "L", row: 3, widthUnits: 1.0, macKeyCode: 37),
        KeyTesterItem(id: 52, name: ";", row: 3, widthUnits: 1.0, macKeyCode: 41),
        KeyTesterItem(id: 53, name: "'", row: 3, widthUnits: 1.0, macKeyCode: 39),
        KeyTesterItem(id: 54, name: "ENTER", row: 3, widthUnits: 2.25, macKeyCode: 36),
        KeyTesterItem(id: 55, name: "PGUP", row: 3, widthUnits: 1.0, macKeyCode: 116),

        // Row 4
        KeyTesterItem(id: 56, winName: "SHIFT", macName: "⇧ SHIFT", row: 4, widthUnits: 2.25, macKeyCode: 56),
        KeyTesterItem(id: 57, name: "Z", row: 4, widthUnits: 1.0, macKeyCode: 6),
        KeyTesterItem(id: 58, name: "X", row: 4, widthUnits: 1.0, macKeyCode: 7),
        KeyTesterItem(id: 59, name: "C", row: 4, widthUnits: 1.0, macKeyCode: 8),
        KeyTesterItem(id: 60, name: "V", row: 4, widthUnits: 1.0, macKeyCode: 9),
        KeyTesterItem(id: 61, name: "B", row: 4, widthUnits: 1.0, macKeyCode: 11),
        KeyTesterItem(id: 62, name: "N", row: 4, widthUnits: 1.0, macKeyCode: 45),
        KeyTesterItem(id: 63, name: "M", row: 4, widthUnits: 1.0, macKeyCode: 46),
        KeyTesterItem(id: 64, name: "<", row: 4, widthUnits: 1.0, macKeyCode: 43),
        KeyTesterItem(id: 65, name: ">", row: 4, widthUnits: 1.0, macKeyCode: 47),
        KeyTesterItem(id: 66, name: "?", row: 4, widthUnits: 1.0, macKeyCode: 44),
        KeyTesterItem(id: 67, winName: "SHIFT", macName: "⇧ SHIFT", row: 4, widthUnits: 1.75, macKeyCode: 60),
        KeyTesterItem(id: 68, name: "▲", row: 4, widthUnits: 1.0, macKeyCode: 126),
        KeyTesterItem(id: 69, name: "PGDN", row: 4, widthUnits: 1.0, macKeyCode: 121),

        // Row 5
        KeyTesterItem(id: 70, winName: "CTRL", macName: "⌃ CONTROL", row: 5, widthUnits: 1.25, macKeyCode: 59),
        KeyTesterItem(id: 71, winName: "WIN", macName: "⌘ CMD", row: 5, widthUnits: 1.25, macKeyCode: 55),
        KeyTesterItem(id: 72, winName: "ALT", macName: "⌥ OPT", row: 5, widthUnits: 1.25, macKeyCode: 58),
        KeyTesterItem(id: 73, name: "SPACE", row: 5, widthUnits: 6.25, macKeyCode: 49),
        KeyTesterItem(id: 74, winName: "ALT", macName: "⌥ OPT", row: 5, widthUnits: 1.25, macKeyCode: 61),
        KeyTesterItem(id: 75, winName: "FN", macName: "FN", row: 5, widthUnits: 1.25, macKeyCode: 63),
        KeyTesterItem(id: 76, name: "◄", row: 5, widthUnits: 1.0, macKeyCode: 123),
        KeyTesterItem(id: 77, name: "▼", row: 5, widthUnits: 1.0, macKeyCode: 125),
        KeyTesterItem(id: 78, name: "►", row: 5, widthUnits: 1.0, macKeyCode: 124)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .center, spacing: 18) {
                // Header Diagnostics Console
                headerConsoleView
                    .frame(maxWidth: 820)

                // 3D Visual Mechanical Switch Actuation Deck
                HStack {
                    Spacer(minLength: 0)
                    actuationMatrixDeck
                        .drawingGroup()
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .center)

                // Live Key Log Tape & Rollover Telemetry
                logTapeView
                    .frame(maxWidth: 820)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 22)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SkeuoTheme.chassisDark)
        .onAppear {
            startEventMonitoring()
        }
        .onDisappear {
            stopEventMonitoring()
        }
    }

    // MARK: - Header Diagnostics Console
    private var headerConsoleView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.16, green: 0.17, blue: 0.20), location: 0.0),
                            .init(color: Color(red: 0.10, green: 0.11, blue: 0.13), location: 0.6),
                            .init(color: Color(red: 0.08, green: 0.09, blue: 0.11), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                .shadow(color: .black.opacity(0.85), radius: 6, y: 3)

            HStack(spacing: 14) {
                // Left: Title & Tested Progress
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        SkeuoLED(isOn: !pressedKeyCodes.isEmpty, color: SkeuoTheme.ledCyan)
                        Text("KEY ACTUATION & NKRO TESTER")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    Text("TESTED SWITCHES: \(testedKeyCodes.count) / \(keys.count) (\(Int(Double(testedKeyCodes.count) / Double(keys.count) * 100))%)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(testedKeyCodes.count == keys.count ? SkeuoTheme.ledGreen : SkeuoTheme.ledCyan)
                }

                Spacer()

                // Center: OS Mode Toggle (Mac vs Windows)
                HStack(spacing: 0) {
                    Button(action: {
                        soundEngine.playSwitchThock()
                        isMacMode = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "apple.logo")
                                .font(.system(size: 9, weight: .bold))
                            Text("MAC")
                                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(
                            isMacMode
                            ? LinearGradient(colors: [SkeuoTheme.ledCyan.opacity(0.35), SkeuoTheme.ledCyan.opacity(0.15)], startPoint: .top, endPoint: .bottom)
                            : LinearGradient(colors: [Color.black.opacity(0.4), Color.black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                        )
                        .foregroundColor(isMacMode ? .white : .gray)
                        .overlay(
                            Rectangle().stroke(isMacMode ? SkeuoTheme.ledCyan : Color.white.opacity(0.1), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)

                    Button(action: {
                        soundEngine.playSwitchThock()
                        isMacMode = false
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "window.vertical.closed")
                                .font(.system(size: 9, weight: .bold))
                            Text("WIN")
                                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(
                            !isMacMode
                            ? LinearGradient(colors: [SkeuoTheme.ledCyan.opacity(0.35), SkeuoTheme.ledCyan.opacity(0.15)], startPoint: .top, endPoint: .bottom)
                            : LinearGradient(colors: [Color.black.opacity(0.4), Color.black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                        )
                        .foregroundColor(!isMacMode ? .white : .gray)
                        .overlay(
                            Rectangle().stroke(!isMacMode ? SkeuoTheme.ledCyan : Color.white.opacity(0.1), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .shadow(color: .black.opacity(0.5), radius: 3, y: 1)

                // Active Key Telemetry Card
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("LAST KEY")
                            .font(.system(size: 8, weight: .black, design: .monospaced))
                            .foregroundColor(.secondary)
                        Text(lastTestedKeyName)
                            .font(.system(size: 11.5, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(RoundedRectangle(cornerRadius: 5).fill(Color.black.opacity(0.6)))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("DURATION")
                            .font(.system(size: 8, weight: .black, design: .monospaced))
                            .foregroundColor(.secondary)
                        Text(lastDurationMs > 0 ? "\(lastDurationMs) ms" : "-- ms")
                            .font(.system(size: 11.5, weight: .black, design: .monospaced))
                            .foregroundColor(SkeuoTheme.ledAmber)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(RoundedRectangle(cornerRadius: 5).fill(Color.black.opacity(0.6)))
                }

                // Reset Matrix Button
                Button(action: {
                    soundEngine.playSwitchThock()
                    pressedKeyCodes.removeAll()
                    testedKeyCodes.removeAll()
                    eventLogs.removeAll()
                    lastTestedKeyName = "--"
                    lastDurationMs = 0
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 9, weight: .bold))
                        Text("RESET")
                            .font(.system(size: 9.5, weight: .black, design: .monospaced))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(LinearGradient(colors: [Color(white: 0.25), Color(white: 0.15)], startPoint: .top, endPoint: .bottom))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.2), lineWidth: 1))
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(14)
        }
    }

    // MARK: - Actuation Matrix Deck
    private var actuationMatrixDeck: some View {
        ZStack {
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
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                .shadow(color: .black.opacity(0.95), radius: 8, x: 0, y: 4)

            VStack(spacing: 5) {
                ForEach(0..<6) { row in
                    HStack(spacing: 5) {
                        ForEach(keys.filter { $0.row == row }) { k in
                            keyTesterButton(k)
                        }
                    }
                }
            }
            .padding(14)
        }
    }

    private func keyTesterButton(_ k: KeyTesterItem) -> some View {
        let isPressed = pressedKeyCodes.contains(k.macKeyCode)
        let isTested = testedKeyCodes.contains(k.macKeyCode)
        let btnWidth = CGFloat(k.widthUnits) * 40 + CGFloat(k.widthUnits - 1) * 5
        let displayName = k.name(isMac: isMacMode)

        return ZStack {
            // Shadow Well
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.black.opacity(0.95))
                .offset(y: isPressed ? 1 : 3)

            // 3D Angled Skirt Profile
            RoundedRectangle(cornerRadius: 5)
                .fill(
                    isPressed
                    ? LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.10, green: 0.50, blue: 0.70), location: 0.0),
                            .init(color: Color(red: 0.05, green: 0.25, blue: 0.40), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    : (isTested
                       ? LinearGradient(
                            stops: [
                                .init(color: Color(red: 0.12, green: 0.35, blue: 0.20), location: 0.0),
                                .init(color: Color(red: 0.08, green: 0.20, blue: 0.12), location: 1.0)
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
                         ))
                )

            // Top Dish
            RoundedRectangle(cornerRadius: 4.5)
                .fill(
                    isPressed
                    ? LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.0, green: 0.70, blue: 0.95), location: 0.0),
                            .init(color: Color(red: 0.0, green: 0.45, blue: 0.70), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    : (isTested
                       ? LinearGradient(
                            stops: [
                                .init(color: Color(red: 0.08, green: 0.24, blue: 0.14), location: 0.0),
                                .init(color: Color(red: 0.04, green: 0.15, blue: 0.08), location: 1.0)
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
                         ))
                )
                .padding(2)

            // Switch Housing Glow
            if isPressed || isTested {
                RoundedRectangle(cornerRadius: 4)
                    .fill((isPressed ? SkeuoTheme.ledCyan : SkeuoTheme.ledGreen).opacity(0.35))
                    .padding(2)
            }

            // Bevel Stroke
            RoundedRectangle(cornerRadius: 4.5)
                .stroke(
                    isPressed
                    ? Color.white
                    : (isTested ? SkeuoTheme.ledGreen.opacity(0.8) : Color.white.opacity(0.12)),
                    lineWidth: isPressed ? 1.5 : 1.0
                )
                .padding(2)

            // Laser-etched Key Legend
            Text(displayName)
                .font(.system(size: k.widthUnits > 1.5 || displayName.count > 4 ? 8.5 : 10.5, weight: .black, design: .monospaced))
                .foregroundColor(isPressed ? .white : (isTested ? SkeuoTheme.ledGreen : Color.white.opacity(0.85)))
                .shadow(color: .black.opacity(0.95), radius: 1, x: 0, y: 1)
                .shadow(color: isPressed ? SkeuoTheme.ledCyan : .clear, radius: 4)
                .padding(.horizontal, 2)
                .lineLimit(1)
        }
        .frame(width: btnWidth, height: 36)
        .offset(y: isPressed ? 2 : 0)
    }

    // MARK: - Key Event Log Tape
    private var logTapeView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(SkeuoTheme.chassisPlate)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                .shadow(color: .black.opacity(0.75), radius: 5, y: 2)

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("ACTUATION TELEMETRY LOG (\(isMacMode ? "macOS" : "Windows") Legends)", systemImage: "waveform.path.ecg")
                        .font(.system(size: 10.5, weight: .black, design: .monospaced))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("ACTIVE HELD KEYS: \(pressedKeyCodes.count)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(pressedKeyCodes.count > 1 ? SkeuoTheme.ledAmber : .secondary)
                }

                if eventLogs.isEmpty {
                    Text("PRESS ANY KEY ON YOUR KEYBOARD TO TEST SWITCH ACTUATION & ROLLOVER...")
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundColor(.gray.opacity(0.6))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 8)
                } else {
                    HStack(spacing: 8) {
                        ForEach(eventLogs.suffix(6)) { entry in
                            HStack(spacing: 4) {
                                Text(entry.name)
                                    .font(.system(size: 10, weight: .black, design: .monospaced))
                                    .foregroundColor(.white)
                                Text("(\(entry.durationMs)ms)")
                                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(SkeuoTheme.ledGreen)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.black.opacity(0.6))
                                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.1), lineWidth: 0.8))
                            )
                        }
                    }
                }
            }
            .padding(14)
        }
    }

    // MARK: - NSEvent Monitoring
    private func startEventMonitoring() {
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp, .flagsChanged]) { event in
            let code = event.keyCode
            let keyItem = keys.first(where: { $0.macKeyCode == code })
            let keyName = keyItem?.name(isMac: isMacMode) ?? "KEY \(code)"
            
            if event.type == .keyDown {
                if !pressedKeyCodes.contains(code) {
                    pressedKeyCodes.insert(code)
                    testedKeyCodes.insert(code)
                    keyPressTimes[code] = Date()
                    lastTestedKeyName = keyName
                    lastTestedKeyCode = code
                    soundEngine.playKeyClick()
                }
            } else if event.type == .keyUp {
                pressedKeyCodes.remove(code)
                soundEngine.playKeyUp()
                if let startTime = keyPressTimes[code] {
                    let dur = Int(Date().timeIntervalSince(startTime) * 1000)
                    lastDurationMs = dur
                    keyPressTimes.removeValue(forKey: code)
                    
                    let entry = KeyLogEntry(name: keyName, code: code, durationMs: dur)
                    eventLogs.append(entry)
                    if eventLogs.count > 20 {
                        eventLogs.removeFirst()
                    }
                }
            } else if event.type == .flagsChanged {
                // Modifier keys (Command, Option, Control, Shift, Caps Lock)
                let isNowPressed = !pressedKeyCodes.contains(code)
                if isNowPressed {
                    pressedKeyCodes.insert(code)
                    testedKeyCodes.insert(code)
                    keyPressTimes[code] = Date()
                    lastTestedKeyName = keyName
                    lastTestedKeyCode = code
                    soundEngine.playKeyClick()
                } else {
                    pressedKeyCodes.remove(code)
                    soundEngine.playKeyUp()
                    if let startTime = keyPressTimes[code] {
                        let dur = Int(Date().timeIntervalSince(startTime) * 1000)
                        lastDurationMs = dur
                        keyPressTimes.removeValue(forKey: code)
                        
                        let entry = KeyLogEntry(name: keyName, code: code, durationMs: dur)
                        eventLogs.append(entry)
                        if eventLogs.count > 20 {
                            eventLogs.removeFirst()
                        }
                    }
                }
            }
            
            // Allow essential system shortcuts to pass through (e.g. Cmd+Q to quit, Cmd+W to close)
            if event.modifierFlags.contains(.command) {
                if let chars = event.charactersIgnoringModifiers?.lowercased() {
                    if chars == "q" {
                        NSApp.terminate(nil)
                        return nil
                    }
                    if chars == "w" || chars == "m" || chars == "h" {
                        return event
                    }
                }
            }
            
            // Consume the event so macOS does NOT play the unhandled key alert sound (NSBeep)
            return nil
        }
    }

    private func stopEventMonitoring() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
        pressedKeyCodes.removeAll()
    }
}
