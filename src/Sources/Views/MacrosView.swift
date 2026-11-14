import SwiftUI

struct MacroEvent: Identifiable, Hashable {
    let id = UUID()
    var type: String // "keydown", "keyup", "delay", "mouse"
    var key: String
    var delayMs: Int
}

struct MacroItem: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var repeatCount: Int
    var repeatMode: String // "once", "loop_held", "toggle"
    var events: [MacroEvent]
}

struct MacrosView: View {
    @State private var macros: [MacroItem] = [
        MacroItem(
            name: "GAMING COMBO [Q-W-E-R]",
            repeatCount: 1,
            repeatMode: "once",
            events: [
                MacroEvent(type: "keydown", key: "Q", delayMs: 0),
                MacroEvent(type: "keyup", key: "Q", delayMs: 40),
                MacroEvent(type: "delay", key: "Delay", delayMs: 60),
                MacroEvent(type: "keydown", key: "W", delayMs: 0),
                MacroEvent(type: "keyup", key: "W", delayMs: 40),
                MacroEvent(type: "delay", key: "Delay", delayMs: 60),
                MacroEvent(type: "keydown", key: "E", delayMs: 0),
                MacroEvent(type: "keyup", key: "E", delayMs: 40),
                MacroEvent(type: "delay", key: "Delay", delayMs: 60),
                MacroEvent(type: "keydown", key: "R", delayMs: 0),
                MacroEvent(type: "keyup", key: "R", delayMs: 40)
            ]
        ),
        MacroItem(
            name: "AUTO-CLICKER [20 CPS]",
            repeatCount: 10,
            repeatMode: "loop_held",
            events: [
                MacroEvent(type: "mouse", key: "Left Click Down", delayMs: 0),
                MacroEvent(type: "mouse", key: "Left Click Up", delayMs: 20),
                MacroEvent(type: "delay", key: "Delay", delayMs: 30)
            ]
        ),
        MacroItem(
            name: "GIT STATUS & LOG",
            repeatCount: 1,
            repeatMode: "once",
            events: [
                MacroEvent(type: "keydown", key: "g", delayMs: 0),
                MacroEvent(type: "keyup", key: "g", delayMs: 30),
                MacroEvent(type: "keydown", key: "i", delayMs: 0),
                MacroEvent(type: "keyup", key: "i", delayMs: 30),
                MacroEvent(type: "keydown", key: "t", delayMs: 0),
                MacroEvent(type: "keyup", key: "t", delayMs: 30),
                MacroEvent(type: "keydown", key: "Space", delayMs: 0),
                MacroEvent(type: "keyup", key: "Space", delayMs: 30),
                MacroEvent(type: "keydown", key: "s", delayMs: 0),
                MacroEvent(type: "keyup", key: "s", delayMs: 30),
                MacroEvent(type: "keydown", key: "Enter", delayMs: 0),
                MacroEvent(type: "keyup", key: "Enter", delayMs: 30)
            ]
        )
    ]

    @State private var selectedMacroId: UUID?
    @State private var isRecording: Bool = false
    @State private var statusMessage: String = "READY"

    var selectedMacro: MacroItem? {
        macros.first(where: { $0.id == selectedMacroId }) ?? macros.first
    }

    var body: some View {
        HStack(spacing: 0) {
            // Left Cartridge Library
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    HStack(spacing: 6) {
                        SkeuoScrew(size: 8)
                        Text("MACRO CASSETTES")
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Button(action: {
                        let newM = MacroItem(name: "NEW CASSETTE", repeatCount: 1, repeatMode: "once", events: [])
                        macros.append(newM)
                        selectedMacroId = newM.id
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .black))
                            .foregroundColor(.white)
                            .padding(6)
                            .background(Circle().fill(Color.white.opacity(0.15)))
                    }
                    .buttonStyle(.plain)
                }

                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(macros) { macro in
                            let isSel = (selectedMacro?.id == macro.id)
                            Button(action: {
                                selectedMacroId = macro.id
                            }) {
                                HStack(spacing: 10) {
                                    SkeuoLED(isOn: isSel, color: SkeuoTheme.ledCyan)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(macro.name)
                                            .font(.system(size: 11, weight: .heavy, design: .monospaced))
                                            .foregroundColor(isSel ? .white : .gray)
                                        Text("\(macro.events.count) ACTIONS • \(macro.repeatMode.uppercased())")
                                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                }
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(isSel ? SkeuoTheme.pbtKeycapActiveTop : SkeuoTheme.pbtKeycapBottom)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(isSel ? SkeuoTheme.ledCyan : Color.white.opacity(0.08), lineWidth: isSel ? 1.5 : 1)
                                        )
                                )
                                .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(16)
            .frame(width: 240)
            .background(SkeuoTheme.chassisPlate)

            Divider()

            // Right Sequence Deck
            if let cur = selectedMacro {
                VStack(alignment: .leading, spacing: 16) {
                    // Action Deck Header
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(SkeuoTheme.chassisPlate)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.1), lineWidth: 1))

                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("SEQUENCE: \(cur.name)")
                                    .font(.system(size: 14, weight: .black, design: .monospaced))
                                    .foregroundColor(.white)
                                Text("BUFFER CAPACITY: \(cur.events.count)/60 STEPS")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(SkeuoTheme.ledCyan)
                            }

                            Spacer()

                            Button(action: {
                                isRecording.toggle()
                                statusMessage = isRecording ? "RECORDING..." : "SAVED TO HARDWARE"
                            }) {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(isRecording ? Color.red : Color.gray)
                                        .frame(width: 8, height: 8)
                                    Text(isRecording ? "STOP RECORDING" : "RECORD ACTIONS")
                                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(isRecording ? Color.red.opacity(0.8) : Color.white.opacity(0.15))
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(14)
                    }

                    // Stepped Timeline Block List
                    ScrollView {
                        VStack(spacing: 6) {
                            ForEach(Array(cur.events.enumerated()), id: \.element.id) { idx, ev in
                                HStack(spacing: 12) {
                                    Text(String(format: "#%02d", idx + 1))
                                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                                        .foregroundColor(.secondary)

                                    ZStack {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(ev.type == "delay" ? Color.orange.opacity(0.2) : SkeuoTheme.ledCyan.opacity(0.2))
                                            .frame(width: 50, height: 20)
                                        Text(ev.type.uppercased())
                                            .font(.system(size: 9, weight: .heavy, design: .monospaced))
                                            .foregroundColor(ev.type == "delay" ? .orange : SkeuoTheme.ledCyan)
                                    }

                                    Text(ev.key)
                                        .font(.system(size: 12, weight: .black, design: .monospaced))
                                        .foregroundColor(.white)

                                    Spacer()

                                    Text("\(ev.delayMs)ms")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(SkeuoTheme.pbtKeycapBottom)
                                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.08), lineWidth: 1))
                                )
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .background(SkeuoTheme.chassisDark)
    }
}
