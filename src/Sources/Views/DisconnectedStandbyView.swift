import SwiftUI

struct DisconnectedStandbyView: View {
    @ObservedObject var device = RoninDeviceManager.shared
    @State private var isScanning: Bool = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var radarAngle: Double = 0.0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Top Master Status Console
                headerConsolePlate
                    .frame(maxWidth: 820)

                // 3D Radar Docking Bay
                radarBayPlate
                    .frame(maxWidth: 820)

                // 3-Step Hardware Quick Link Guide
                connectionStepsDeck
                    .frame(maxWidth: 820)

                // Tactical Hardware Scan Button
                scanActionButton
                    .frame(maxWidth: 820)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SkeuoTheme.chassisDark)
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.0),
                    .init(color: .black, location: 0.02),
                    .init(color: .black, location: 0.98),
                    .init(color: .clear, location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .onAppear {
            withAnimation(.linear(duration: 4.0).repeatForever(autoreverses: false)) {
                radarAngle = 360.0
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseScale = 1.15
            }
        }
    }

    // MARK: - Top Header Console Plate
    private var headerConsolePlate: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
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
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                .shadow(color: .black.opacity(0.85), radius: 6, x: 0, y: 3)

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

            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(SkeuoTheme.chromeCollar)
                        .frame(width: 44, height: 44)
                        .shadow(color: .black.opacity(0.8), radius: 3, y: 2)

                    Circle()
                        .fill(LinearGradient(
                            colors: [Color.red.opacity(0.8), Color(red: 0.5, green: 0.05, blue: 0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        ))
                        .frame(width: 36, height: 36)

                    Image(systemName: "bolt.horizontal.circle.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .shadow(color: Color.red, radius: 4)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        SkeuoLED(isOn: true, color: device.isDongleConnected ? SkeuoTheme.ledAmber : SkeuoTheme.ledRed)
                        Text(device.isDongleConnected ? "DONGLE READY // KEYBOARD POWER OFF" : "STANDBY // WAITING FOR HARDWARE LINK")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 1, y: 1)
                    }
                    Text(device.isDongleConnected ? "2.4G USB DONGLE DETECTED. FLIP POWER SWITCH UNDER KEYBOARD TO '2.4G'." : "NO EVOFOX RONIN KEYBOARD DETECTED ON 2.4G OR USB-C PIPELINE")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(device.isDongleConnected ? SkeuoTheme.ledAmber : .secondary)
                }

                Spacer()

                // Protocol Telemetry Tag
                VStack(alignment: .trailing, spacing: 2) {
                    Text("PIPE: 0xFF02 // 0x0002")
                        .font(.system(size: 9, weight: .heavy, design: .monospaced))
                        .foregroundColor(SkeuoTheme.ledCyan)
                    Text("VID: 0x1A2C • PID: 0x8FF0 / 0xA157")
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.black.opacity(0.6))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.1), lineWidth: 1))
                )
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 16)
        }
    }

    // MARK: - 3D Radar Docking Bay
    private var radarBayPlate: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.05, green: 0.055, blue: 0.065), location: 0.0),
                            .init(color: Color(red: 0.02, green: 0.025, blue: 0.03), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(SkeuoTheme.metallicBevel, lineWidth: 1.2))
                .shadow(color: .black.opacity(0.95), radius: 8, x: 0, y: 4)

            VStack(spacing: 16) {
                // Interactive Radar Scope
                ZStack {
                    // Outer Milled Bezel
                    Circle()
                        .fill(SkeuoTheme.chromeCollar)
                        .frame(width: 140, height: 140)
                        .shadow(color: .black.opacity(0.85), radius: 6, y: 3)

                    // CRT Cathode Tube Well
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(red: 0.02, green: 0.08, blue: 0.10), Color.black],
                                center: .center,
                                startRadius: 10,
                                endRadius: 65
                            )
                        )
                        .frame(width: 130, height: 130)

                    // Concentric Radar Range Rings
                    Circle()
                        .stroke(SkeuoTheme.ledCyan.opacity(0.25), lineWidth: 1)
                        .frame(width: 40, height: 40)
                    Circle()
                        .stroke(SkeuoTheme.ledCyan.opacity(0.20), lineWidth: 1)
                        .frame(width: 80, height: 80)
                    Circle()
                        .stroke(SkeuoTheme.ledCyan.opacity(0.30), lineWidth: 1.2)
                        .frame(width: 120, height: 120)

                    // Crosshair Graticule
                    Rectangle()
                        .fill(SkeuoTheme.ledCyan.opacity(0.2))
                        .frame(width: 120, height: 1)
                    Rectangle()
                        .fill(SkeuoTheme.ledCyan.opacity(0.2))
                        .frame(width: 1, height: 120)

                    // Rotating Radar Sweep Beam
                    Circle()
                        .fill(
                            AngularGradient(
                                gradient: Gradient(stops: [
                                    .init(color: SkeuoTheme.ledCyan.opacity(0.45), location: 0.0),
                                    .init(color: SkeuoTheme.ledCyan.opacity(0.0), location: 0.25),
                                    .init(color: Color.clear, location: 1.0)
                                ]),
                                center: .center
                            )
                        )
                        .frame(width: 128, height: 128)
                        .rotationEffect(.degrees(radarAngle))

                    // Center Pulsing Target Blip
                    Circle()
                        .fill(device.isDongleConnected ? SkeuoTheme.ledAmber : SkeuoTheme.ledRed)
                        .frame(width: 10, height: 10)
                        .scaleEffect(pulseScale)
                        .shadow(color: (device.isDongleConnected ? SkeuoTheme.ledAmber : SkeuoTheme.ledRed).opacity(0.9), radius: 6)
                }
                .padding(.top, 10)

                VStack(spacing: 4) {
                    Text(device.isDongleConnected ? "AWAITING KEYBOARD RF BEACON" : "ACTIVE HARDWARE BUS SCANNER")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                        .shadow(color: .black, radius: 1, y: 1)
                    Text(device.isDongleConnected ? "Dongle connected (0x8FF0) • Turn keyboard switch to 2.4G to establish link..." : "Listening on macOS IOKit HID Manager for Shinetek SF09-157...")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(SkeuoTheme.ledCyan)
                }
            }
            .padding(24)
        }
    }

    // MARK: - 3-Step Hardware Quick Link Guide
    private var connectionStepsDeck: some View {
        HStack(spacing: 14) {
            stepCard(
                num: "01",
                icon: device.isDongleConnected ? "checkmark.circle.fill" : "antenna.radiowaves.left.and.right",
                title: device.isDongleConnected ? "DONGLE ATTACHED" : "INSERT DONGLE / WIRE",
                description: device.isDongleConnected ? "2.4GHz transceiver detected on USB port (PID 0x8FF0). Ready for RF link." : "Plug the 2.4G wireless USB dongle or connect the braided USB-C cable directly to your Mac.",
                isHighlighted: !device.isDongleConnected,
                isCompleted: device.isDongleConnected
            )

            stepCard(
                num: "02",
                icon: "power",
                title: "SET SWITCH TO 2.4G",
                description: "Flip the mechanical power toggle under the keyboard to '2.4G' or 'ON' for wired communication.",
                isHighlighted: device.isDongleConnected,
                isCompleted: false
            )

            stepCard(
                num: "03",
                icon: "lock.open.fill",
                title: "AUTO-HANDSHAKE",
                description: "Antigravity instantly verifies the Shinetek handshake and unlocks all features.",
                isHighlighted: false,
                isCompleted: false
            )
        }
    }

    private func stepCard(num: String, icon: String, title: String, description: String, isHighlighted: Bool = false, isCompleted: Bool = false) -> some View {
        let strokeColor: Color = isHighlighted ? SkeuoTheme.ledAmber : (isCompleted ? SkeuoTheme.ledGreen : Color.white.opacity(0.18))
        let numColor: Color = isCompleted ? SkeuoTheme.ledGreen : (isHighlighted ? SkeuoTheme.ledAmber : SkeuoTheme.ledCyan)
        let iconColor: Color = isCompleted ? SkeuoTheme.ledGreen : (isHighlighted ? SkeuoTheme.ledAmber : .white.opacity(0.8))

        return ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.14, green: 0.15, blue: 0.18), location: 0.0),
                            .init(color: Color(red: 0.09, green: 0.10, blue: 0.12), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(strokeColor, lineWidth: (isHighlighted || isCompleted) ? 1.5 : 1.0)
                )
                .shadow(color: isHighlighted ? SkeuoTheme.ledAmber.opacity(0.3) : .black.opacity(0.75), radius: 4, y: 2)

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.8))
                            .frame(width: 26, height: 26)
                        Text(num)
                            .font(.system(size: 10, weight: .black, design: .monospaced))
                            .foregroundColor(numColor)
                    }

                    Spacer()

                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(iconColor)
                }

                Text(title)
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(.white)

                Text(description)
                    .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
        }
        .frame(maxWidth: .infinity, minHeight: 125, alignment: .topLeading)
    }

    // MARK: - Tactical Hardware Scan Button
    private var scanActionButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isScanning = true
            }
            device.scanDevices()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation {
                    isScanning = false
                }
            }
        }) {
            HStack(spacing: 10) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 14, weight: .black))
                    .rotationEffect(.degrees(isScanning ? 360 : 0))
                    .animation(isScanning ? .linear(duration: 0.8).repeatForever(autoreverses: false) : .default, value: isScanning)

                Text(isScanning ? "POLLING USB/HID INTERFACES..." : "INITIATE HARDWARE SCAN NOW")
                    .font(.system(size: 12, weight: .black, design: .monospaced))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                stops: [
                                    .init(color: Color(red: 0.24, green: 0.32, blue: 0.44), location: 0.0),
                                    .init(color: Color(red: 0.12, green: 0.16, blue: 0.24), location: 1.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(SkeuoTheme.ledCyan.opacity(0.85), lineWidth: 1.4)
                }
            )
            .shadow(color: SkeuoTheme.ledCyan.opacity(0.4), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
    }
}
