import SwiftUI

enum NavigationTab: String, CaseIterable, Identifiable {
    case lighting = "Lighting"
    case remap = "Key Remap"
    case keyTester = "Key Tester"
    case macros = "Macros"
    case settings = "Settings"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .lighting: return "LIGHTING"
        case .remap: return "KEY REMAP"
        case .keyTester: return "KEY TESTER"
        case .macros: return "MACROS"
        case .settings: return "SETTINGS"
        }
    }

    var icon: String {
        switch self {
        case .lighting: return "sun.max.fill"
        case .remap: return "keyboard"
        case .keyTester: return "waveform.path.ecg"
        case .macros: return "bolt.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct ContentView: View {
    @ObservedObject var device = RoninDeviceManager.shared
    @State private var selectedTab: NavigationTab = .lighting

    var body: some View {
        HStack(spacing: 0) {
            // MARK: - Tactical Rack-Mount Sidebar
            VStack(alignment: .leading, spacing: 14) {
                // TOP LEFT: Hardware Link & Battery Telemetry Console (Swapped to Top)
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                stops: [
                                    .init(color: Color(red: 0.12, green: 0.14, blue: 0.17), location: 0.0),
                                    .init(color: Color(red: 0.06, green: 0.07, blue: 0.09), location: 1.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2)
                        )
                        .shadow(color: .black.opacity(0.75), radius: 5, y: 3)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            let linkColor = device.isConnected ? SkeuoTheme.ledGreen : (device.isDongleConnected ? SkeuoTheme.ledAmber : SkeuoTheme.ledRed)
                            let linkText = device.isConnected ? "LINK: CONNECTED" : (device.isDongleConnected ? "LINK: KEYBOARD OFF" : "LINK: DISCONNECTED")
                            SkeuoLED(isOn: true, color: linkColor)
                            Text(linkText)
                                .font(.system(size: 10, weight: .black, design: .monospaced))
                                .foregroundColor(linkColor)
                                .shadow(color: linkColor.opacity(0.6), radius: 3)
                            Spacer()
                            Button(action: {
                                device.refreshBattery()
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(SkeuoTheme.chromeCollar)
                                        .frame(width: 20, height: 20)
                                    Circle()
                                        .fill(Color(white: 0.2))
                                        .frame(width: 16, height: 16)
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 9, weight: .heavy))
                                        .foregroundColor(.white)
                                }
                            }
                            .buttonStyle(.plain)
                        }

                        // Battery Bar (Live Telemetry Only)
                        HStack(spacing: 5) {
                            Text("PWR:")
                                .font(.system(size: 9, weight: .black, design: .monospaced))
                                .foregroundColor(.secondary)

                            if device.isConnected && (device.isBatteryLoading || device.batteryLevel <= 0) {
                                HStack(spacing: 6) {
                                    ProgressView()
                                        .scaleEffect(0.55)
                                        .frame(width: 12, height: 12)
                                    Text("READING BATTERY...")
                                        .font(.system(size: 8.5, weight: .black, design: .monospaced))
                                        .foregroundColor(SkeuoTheme.ledAmber)
                                        .shadow(color: SkeuoTheme.ledAmber.opacity(0.7), radius: 2)
                                }
                                Spacer(minLength: 0)
                            } else {
                                ForEach(0..<5) { idx in
                                    let isLit = device.isConnected && (device.batteryLevel / 20) > idx
                                    RoundedRectangle(cornerRadius: 1.5)
                                        .fill(
                                            isLit
                                            ? (device.batteryLevel > 30 ? SkeuoTheme.ledGreen : SkeuoTheme.ledAmber)
                                            : Color.white.opacity(0.08)
                                        )
                                        .frame(width: 10, height: 12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 1.5)
                                                .stroke(isLit ? Color.white.opacity(0.4) : Color.clear, lineWidth: 0.6)
                                        )
                                        .shadow(color: isLit ? (device.batteryLevel > 30 ? SkeuoTheme.ledGreen : SkeuoTheme.ledAmber).opacity(0.7) : .clear, radius: 2)
                                }
                                Spacer()
                                Text(device.isConnected && device.batteryLevel > 0 ? "\(device.batteryLevel)%" : "--%")
                                    .font(.system(size: 9, weight: .black, design: .monospaced))
                                    .foregroundColor(device.isConnected && device.batteryLevel > 0 ? (device.batteryLevel > 25 ? SkeuoTheme.ledGreen : SkeuoTheme.ledAmber) : .gray)
                            }
                        }

                        Text(device.isConnected ? "\(device.connectionMode.uppercased()) • \(device.firmwareVersion)" : (device.isDongleConnected ? "2.4G DONGLE ACTIVE" : "PLUG IN 2.4G DONGLE"))
                            .font(.system(size: 9, weight: .heavy, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    .padding(14)
                }
                .padding(.horizontal, 14)
                .padding(.top, 14)

                // Tactical Rack Navigation Buttons (Locked Until Keyboard is Powered On)
                VStack(spacing: 8) {
                    ForEach(NavigationTab.allCases) { tab in
                        let isSelected = (selectedTab == tab) && device.isConnected
                        let isLocked = !device.isConnected
                        Button(action: {
                            if device.isConnected {
                                selectedTab = tab
                            }
                        }) {
                            HStack(spacing: 12) {
                                SkeuoLED(isOn: isSelected, color: isLocked ? Color.gray.opacity(0.2) : SkeuoTheme.ledCyan)
                                Image(systemName: isLocked ? "lock.fill" : tab.icon)
                                    .font(.system(size: 13, weight: isSelected ? .bold : .medium))
                                    .foregroundColor(isSelected ? .white : (isLocked ? Color.white.opacity(0.25) : .gray))
                                    .frame(width: 22)
                                    .shadow(color: isSelected ? SkeuoTheme.ledCyan.opacity(0.6) : .clear, radius: 3)
                                Text(tab.label)
                                    .font(.system(size: 11, weight: .black, design: .monospaced))
                                    .foregroundColor(isSelected ? .white : (isLocked ? Color.white.opacity(0.3) : .gray))
                                Spacer()
                                if isLocked {
                                    Text("LOCKED")
                                        .font(.system(size: 8, weight: .heavy, design: .monospaced))
                                        .foregroundColor(Color.white.opacity(0.25))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(
                                            RoundedRectangle(cornerRadius: 4)
                                                .fill(Color.black.opacity(0.5))
                                        )
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(
                                ZStack {
                                    if isSelected {
                                        // Depressed 3D Button Well
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(
                                                LinearGradient(
                                                    stops: [
                                                        .init(color: Color.black.opacity(0.85), location: 0.0),
                                                        .init(color: Color(red: 0.12, green: 0.16, blue: 0.22), location: 0.7),
                                                        .init(color: Color(red: 0.14, green: 0.20, blue: 0.28), location: 1.0)
                                                    ],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                )
                                            )
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(SkeuoTheme.ledCyan.opacity(0.85), lineWidth: 1.2)
                                    } else {
                                        // Raised 3D Button Surface
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(
                                                LinearGradient(
                                                    stops: [
                                                        .init(color: Color(white: isLocked ? 0.12 : 0.18), location: 0.0),
                                                        .init(color: Color(white: isLocked ? 0.08 : 0.11), location: 0.8),
                                                        .init(color: Color(white: isLocked ? 0.06 : 0.08), location: 1.0)
                                                    ],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                )
                                            )
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.white.opacity(isLocked ? 0.06 : 0.12), lineWidth: 1)
                                    }
                                }
                            )
                            .shadow(color: isSelected ? SkeuoTheme.ledCyan.opacity(0.35) : .black.opacity(0.6), radius: isSelected ? 4 : 2, y: isSelected ? 0 : 2)
                        }
                        .buttonStyle(.plain)
                        .disabled(isLocked)
                    }
                }
                .padding(.horizontal, 14)

                Spacer()

                // BOTTOM LEFT: Milled Hardware Brand Plate (Swapped to Bottom)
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
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2)
                        )
                        .shadow(color: .black.opacity(0.85), radius: 5, x: 0, y: 3)

                    // Corner hex screws
                    VStack {
                        HStack {
                            SkeuoScrew(size: 7)
                            Spacer()
                            SkeuoScrew(size: 7)
                        }
                        Spacer()
                        HStack {
                            SkeuoScrew(size: 7)
                            Spacer()
                            SkeuoScrew(size: 7)
                        }
                    }
                    .padding(6)

                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(SkeuoTheme.chromeCollar)
                                .frame(width: 36, height: 36)
                                .shadow(color: .black.opacity(0.7), radius: 2, y: 1)

                            if let logoUrl = Bundle.main.url(forResource: "logo", withExtension: "png"),
                               let nsImg = NSImage(contentsOf: logoUrl) {
                                Image(nsImage: nsImg)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 30, height: 30)
                                    .clipShape(Circle())
                                    .shadow(color: SkeuoTheme.ledCyan.opacity(0.5), radius: 3)
                            } else {
                                Circle()
                                    .fill(LinearGradient(
                                        colors: [Color(red: 0.95, green: 0.15, blue: 0.25), Color(red: 0.50, green: 0.05, blue: 0.10)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ))
                                    .frame(width: 30, height: 30)
                                    .shadow(color: Color.red.opacity(0.6), radius: 5)

                                Image(systemName: "keyboard.fill")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                    .shadow(color: .white.opacity(0.8), radius: 2)
                            }
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text("EVOFOX RONIN")
                                .font(.system(size: 13, weight: .black, design: .monospaced))
                                .foregroundColor(.white)
                                .shadow(color: .black, radius: 1, y: 1)
                            Text("STUDIO DECK // SF09")
                                .font(.system(size: 9, weight: .black, design: .monospaced))
                                .foregroundColor(SkeuoTheme.ledCyan)
                                .shadow(color: SkeuoTheme.ledCyan.opacity(0.6), radius: 3)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
            }
            .frame(width: 240)
            .background(SkeuoTheme.chassisDark)
            .overlay(
                Rectangle()
                    .frame(width: 1.5)
                    .foregroundStyle(SkeuoTheme.metallicBevel),
                alignment: .trailing
            )

            // MARK: - Detail Content Deck
            VStack(spacing: 0) {
                if device.isConnected {
                    // Feature Studios (Active Link)
                    Group {
                        switch selectedTab {
                        case .lighting:
                            LightingView()
                        case .remap:
                            KeyRemapView()
                        case .keyTester:
                            KeyTesterView()
                        case .macros:
                            MacrosView()
                        case .settings:
                            SettingsView()
                        }
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                } else {
                    // 3D Skeuomorphic Disconnected Standby Console
                    DisconnectedStandbyView()
                        .transition(.opacity.combined(with: .scale(scale: 0.98)))
                }

                // Global Bottom Status Line (No Duplicate "Connected" or "Link")
                HStack(spacing: 8) {
                    SkeuoLED(isOn: device.isConnected, color: device.isConnected ? SkeuoTheme.ledCyan : SkeuoTheme.ledAmber)
                    let statusLabel: String = {
                        if device.isConnected {
                            if device.statusMessage.contains("Switched Off") || device.statusMessage.contains("Awaiting") {
                                return "READY • \(device.connectionMode.uppercased()) LINK ACTIVE"
                            }
                            return device.statusMessage.uppercased()
                        } else {
                            return device.statusMessage.uppercased()
                        }
                    }()
                    Text(statusLabel)
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundColor(.white.opacity(0.9))
                    Spacer()
                    Text("SHINETEK SF09-157 // IOKIT VENDOR PIPE (0xFF02)")
                        .font(.system(size: 9, weight: .black, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Color(red: 0.04, green: 0.045, blue: 0.055))
                .overlay(Rectangle().frame(height: 1).foregroundColor(Color.white.opacity(0.12)), alignment: .top)
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: device.isConnected)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 1060, minHeight: 740)
    }
}
