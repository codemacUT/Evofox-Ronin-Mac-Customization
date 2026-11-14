import SwiftUI

struct SettingsView: View {
    @ObservedObject var device = RoninDeviceManager.shared
    @ObservedObject var profileManager = ProfileManager.shared
    @ObservedObject var soundEngine = SkeuoSoundEngine.shared
    @State private var showResetAlert = false
    @State private var showNewProfileDialog = false
    @State private var profileNameInput = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // MARK: - Hardware Telemetry Deck
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(SkeuoTheme.chassisPlate)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.6), radius: 6, y: 3)

                    // Corner Screws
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
                    .padding(8)

                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            HStack(spacing: 8) {
                                SkeuoLED(isOn: device.isConnected, color: SkeuoTheme.ledGreen)
                                Text("SYSTEM TELEMETRY & HARDWARE CONTROLLER")
                                    .font(.system(size: 13, weight: .black, design: .monospaced))
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            Text(device.isConnected ? "LINK: ACTIVE" : "LINK: OFFLINE")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(device.isConnected ? SkeuoTheme.ledGreen : SkeuoTheme.ledRed)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.black.opacity(0.6))
                                .cornerRadius(4)
                        }

                        Divider()

                        Grid(alignment: .leading, horizontalSpacing: 28, verticalSpacing: 10) {
                            GridRow {
                                Text("PRODUCT MODEL:")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(.secondary)
                                Text(device.deviceName.uppercased())
                                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                                    .foregroundColor(.white)

                                Text("RADIO MODE:")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(.secondary)
                                Text(device.connectionMode.uppercased())
                                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                                    .foregroundColor(SkeuoTheme.ledCyan)
                            }

                            GridRow {
                                Text("FIRMWARE:")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(.secondary)
                                Text(device.firmwareVersion)
                                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                                    .foregroundColor(.white)

                                Text("BATTERY RESERVE:")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(.secondary)

                                // Multi-segment LED Battery Meter
                                HStack(spacing: 3) {
                                    if device.isBatteryLoading || device.batteryLevel <= 0 {
                                        HStack(spacing: 6) {
                                            ProgressView()
                                                .scaleEffect(0.65)
                                                .frame(width: 14, height: 14)
                                            Text("READING BATTERY...")
                                                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                                                .foregroundColor(SkeuoTheme.ledAmber)
                                                .shadow(color: SkeuoTheme.ledAmber.opacity(0.8), radius: 2)
                                                .padding(.leading, 2)
                                        }
                                    } else {
                                        ForEach(0..<5) { seg in
                                            let lit = (device.batteryLevel / 20) > seg
                                            RoundedRectangle(cornerRadius: 1)
                                                .fill(
                                                    lit
                                                    ? (device.batteryLevel > 30 ? SkeuoTheme.ledGreen : SkeuoTheme.ledAmber)
                                                    : Color.white.opacity(0.1)
                                                )
                                                .frame(width: 8, height: 12)
                                                .shadow(color: lit ? SkeuoTheme.ledGreen.opacity(0.6) : .clear, radius: 2)
                                        }
                                        Text("\(device.batteryLevel)%")
                                            .font(.system(size: 11, weight: .black, design: .monospaced))
                                            .foregroundColor(device.batteryLevel > 25 ? SkeuoTheme.ledGreen : SkeuoTheme.ledAmber)
                                            .padding(.leading, 4)
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                }

                // MARK: - FN Layer Switch Mode
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("FN LAYER MODE SWITCH", systemImage: "command")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.85))
                        Spacer()
                    }

                    HStack(spacing: 14) {
                        modeRockerCard(
                            title: "NORMAL MODE",
                            subtitle: "HOLD FN KEY TO ACTUATE LAYER",
                            isSelected: device.fnMode == 0
                        ) {
                            device.fnMode = 0
                            device.applyPerformanceSettings()
                        }

                        modeRockerCard(
                            title: "FN SWITCH MODE",
                            subtitle: "PRESS ONCE TO TOGGLE LAYER",
                            isSelected: device.fnMode == 1
                        ) {
                            device.fnMode = 1
                            device.applyPerformanceSettings()
                        }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(SkeuoTheme.chassisPlate)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
                )

                // MARK: - Keyboard Sleep Timeouts
                VStack(alignment: .leading, spacing: 12) {
                    Label("POWERSAVE SLEEP TIMERS", systemImage: "moon.fill")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.85))

                    HStack(spacing: 10) {
                        sleepTimerTile(level: 1, title: "LEVEL 1", desc: "Level 1: 2m | Level 2: 30m")
                        sleepTimerTile(level: 2, title: "LEVEL 2", desc: "Level 1: 15m | Level 2: 40m")
                        sleepTimerTile(level: 3, title: "LEVEL 3", desc: "Level 1: 30m | Level 2: 60m")
                        sleepTimerTile(level: 4, title: "NEVER", desc: "Always On (No Sleep)")
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(SkeuoTheme.chassisPlate)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
                )

                // MARK: - Debounce Latency Response Time
                VStack(alignment: .leading, spacing: 12) {
                    Label("KEY DEBOUNCE RESPONSE LATENCY", systemImage: "gauge.with.dots.needle.bottom.50percent")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.85))

                    HStack(spacing: 12) {
                        responseTile(level: 1, title: "LEVEL 1 (RECOMMENDED)", desc: "Wired: 2-3ms | 2.4G: 5-6ms")
                        responseTile(level: 2, title: "LEVEL 2 (STABLE)", desc: "Wired: 4-5ms | 2.4G: 7-8ms")
                        responseTile(level: 3, title: "LEVEL 3 (SAFE)", desc: "Wired: 6-7ms | 2.4G: 9-10ms")
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(SkeuoTheme.chassisPlate)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
                )

                // MARK: - Hardware Profiles & Presets (.ronin)
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Label("HARDWARE PROFILES & ARCHIVES (.RONIN)", systemImage: "doc.badge.gearshape.fill")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.85))
                        Spacer()
                        
                        Button(action: {
                            profileManager.importProfile(device: device)
                        }) {
                            HStack(spacing: 5) {
                                Image(systemName: "square.and.arrow.down.fill")
                                Text("IMPORT .RONIN")
                                    .font(.system(size: 9.5, weight: .black, design: .monospaced))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(LinearGradient(colors: [Color(white: 0.25), Color(white: 0.15)], startPoint: .top, endPoint: .bottom))
                                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.18), lineWidth: 1))
                            )
                        }
                        .buttonStyle(.plain)

                        Button(action: {
                            profileNameInput = "My Profile"
                            showNewProfileDialog = true
                        }) {
                            HStack(spacing: 5) {
                                Image(systemName: "plus.circle.fill")
                                Text("SAVE CURRENT")
                                    .font(.system(size: 9.5, weight: .black, design: .monospaced))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(LinearGradient(colors: [Color(red: 0.15, green: 0.35, blue: 0.55), Color(red: 0.08, green: 0.20, blue: 0.35)], startPoint: .top, endPoint: .bottom))
                                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(SkeuoTheme.ledCyan.opacity(0.6), lineWidth: 1))
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // Profiles Horizontal List
                    HStack(spacing: 10) {
                        ForEach(profileManager.profiles) { p in
                            let isCurrent = (profileManager.activeProfileName == p.name)
                            Button(action: {
                                profileManager.applyProfile(p, device: device)
                            }) {
                                HStack(spacing: 8) {
                                    SkeuoLED(isOn: isCurrent, color: SkeuoTheme.ledCyan)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(p.name.uppercased())
                                            .font(.system(size: 10, weight: .black, design: .monospaced))
                                            .foregroundColor(isCurrent ? .white : .gray)
                                        Text("MODE #\(p.effectId) • B\(p.brightness)")
                                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Button(action: {
                                        profileManager.exportProfile(p)
                                    }) {
                                        Image(systemName: "square.and.arrow.up")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundColor(.white.opacity(0.6))
                                            .padding(4)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 7)
                                        .fill(isCurrent ? SkeuoTheme.pbtKeycapActiveTop : Color.black.opacity(0.5))
                                        .overlay(RoundedRectangle(cornerRadius: 7).stroke(isCurrent ? SkeuoTheme.ledCyan.opacity(0.7) : Color.white.opacity(0.08), lineWidth: 1))
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(SkeuoTheme.chassisPlate)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
                )

                // MARK: - Tactile Mechanical Audio Feedback
                VStack(alignment: .leading, spacing: 12) {
                    Label("TACTILE SOUND EFFECTS", systemImage: "speaker.wave.2.fill")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.85))

                    HStack(spacing: 14) {
                        modeRockerCard(
                            title: "MECHANICAL AUDIO ACTIVE",
                            subtitle: "PLAY SUBTLE KEYPRESS AND SWITCH THOCKS",
                            isSelected: soundEngine.isSoundEnabled
                        ) {
                            soundEngine.isSoundEnabled = true
                            soundEngine.playSwitchThock()
                        }

                        modeRockerCard(
                            title: "MUTE SOUND EFFECTS",
                            subtitle: "SILENT DIGITAL OPERATION",
                            isSelected: !soundEngine.isSoundEnabled
                        ) {
                            soundEngine.isSoundEnabled = false
                        }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(SkeuoTheme.chassisPlate)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
                )

                // MARK: - Factory Reset Emergency Guard
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 0.12, green: 0.08, blue: 0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red.opacity(0.3), lineWidth: 1)
                        )

                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("RESTORE FACTORY SETTINGS")
                                .font(.system(size: 12, weight: .black, design: .monospaced))
                                .foregroundColor(.red)
                            Text("REVERTS ALL LIGHTING, REMAPS, AND SLEEP TIMERS TO HARDWARE DEFAULT")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Button(action: {
                            showResetAlert = true
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.counterclockwise.circle.fill")
                                Text("EXECUTE RESET")
                                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(LinearGradient(colors: [Color.red, Color(red: 0.6, green: 0.1, blue: 0.1)], startPoint: .top, endPoint: .bottom))
                                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.3), lineWidth: 1))
                            )
                            .shadow(color: Color.red.opacity(0.5), radius: 4, y: 1)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(16)
                }
            }
            .padding(22)
        }
        .background(SkeuoTheme.chassisDark)
        .alert("Confirm Factory Reset", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset Keyboard", role: .destructive) {
                device.restoreFactorySettings()
            }
        } message: {
            Text("This will flash the keyboard's EEPROM back to factory default. Custom remaps and lighting modes will be reset.")
        }
        .alert("Save Profile Preset", isPresented: $showNewProfileDialog) {
            TextField("Profile Name", text: $profileNameInput)
            Button("Cancel", role: .cancel) {}
            Button("Save Profile") {
                if !profileNameInput.isEmpty {
                    profileManager.saveCurrentAsProfile(name: profileNameInput, device: device)
                }
            }
        } message: {
            Text("Enter a unique name to archive the current lighting mode, custom key colors, and fader levels into a reusable profile.")
        }
    }

    private func modeRockerCard(title: String, subtitle: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                SkeuoLED(isOn: isSelected, color: SkeuoTheme.ledCyan)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 11, weight: .heavy, design: .monospaced))
                        .foregroundColor(isSelected ? .white : .gray)
                    Text(subtitle)
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? SkeuoTheme.pbtKeycapActiveTop : SkeuoTheme.pbtKeycapBottom)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isSelected ? SkeuoTheme.ledCyan : Color.white.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
                    )
            )
            .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }

    private func sleepTimerTile(level: Int, title: String, desc: String) -> some View {
        let isSelected = device.sleepLevel == level
        return Button(action: {
            device.sleepLevel = level
            device.applyPerformanceSettings()
        }) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title)
                        .font(.system(size: 11, weight: .heavy, design: .monospaced))
                        .foregroundColor(isSelected ? SkeuoTheme.ledCyan : .white.opacity(0.8))
                    Spacer()
                    SkeuoLED(isOn: isSelected, color: SkeuoTheme.ledCyan)
                }
                Text(desc)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? SkeuoTheme.pbtKeycapActiveTop : SkeuoTheme.pbtKeycapBottom)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isSelected ? SkeuoTheme.ledCyan : Color.white.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
                    )
            )
            .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }

    private func responseTile(level: Int, title: String, desc: String) -> some View {
        let isSelected = device.responseLevel == level
        return Button(action: {
            device.responseLevel = level
            device.applyPerformanceSettings()
        }) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title)
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundColor(isSelected ? SkeuoTheme.ledCyan : .white.opacity(0.8))
                    Spacer()
                    SkeuoLED(isOn: isSelected, color: SkeuoTheme.ledCyan)
                }
                Text(desc)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? SkeuoTheme.pbtKeycapActiveTop : SkeuoTheme.pbtKeycapBottom)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isSelected ? SkeuoTheme.ledCyan : Color.white.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
                    )
            )
            .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }
}
