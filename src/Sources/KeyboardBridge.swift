import Foundation
import IOKit
import IOKit.hid
import SwiftUI
import Combine

public struct LightingEffect: Identifiable, Hashable {
    public let id: Int
    public let name: String
    public let icon: String
    public let description: String
    public let supportsColor: Bool
    public let supportsSpeed: Bool
    public let supportsDirection: Bool
}

public let allLightingEffects: [LightingEffect] = [
    LightingEffect(id: 1, name: "Flow", icon: "water.waves", description: "Smooth gradient waves flowing across keys", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 2, name: "Starry", icon: "star.fill", description: "Keys twinkle softly like distant stars", supportsColor: false, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 3, name: "Ripple", icon: "circle.circle", description: "Concentric circular ripples radiating outwards", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 4, name: "Laser", icon: "bolt.fill", description: "High-speed laser light sweeps on keypress", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 5, name: "Spectrum", icon: "rainbow", description: "Continuous cycling spectrum across all keys", supportsColor: false, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 6, name: "Kaleidoscope", icon: "camera.filters", description: "Prismatic kaleidoscopic color reflections", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 7, name: "Constant", icon: "sun.max.fill", description: "Static solid color across all keys", supportsColor: true, supportsSpeed: false, supportsDirection: false),
    LightingEffect(id: 8, name: "Breath", icon: "lungs.fill", description: "Pulsing rhythmic breathing lighting effect", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 9, name: "Cross Flow", icon: "arrow.left.and.right.circle", description: "Horizontal and vertical intersecting light waves", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 10, name: "Float", icon: "cloud.fill", description: "Soft floating ambient glow clusters", supportsColor: false, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 11, name: "Snow", icon: "snow", description: "Soft drifting flakes gliding down the keyboard", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 12, name: "Jianghua", icon: "leaf.fill", description: "Blooming flower patterns spanning key rows", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 13, name: "Snake", icon: "point.topleft.down.curvedto.point.bottomright.up", description: "Serpentine trail moving through key columns", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 14, name: "Tornado", icon: "tornado", description: "Swirling vortex radiating outwards", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 15, name: "Impact", icon: "sparkles", description: "Pressed keys burst with radiant light", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 16, name: "Rain", icon: "cloud.rain.fill", description: "Random falling digital light drops", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 17, name: "Windmill", icon: "fan.fill", description: "Rotational windmill beam sweep", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 18, name: "Sine", icon: "waveform.path", description: "Oscillating sinusoidal brightness wave", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 19, name: "Horse", icon: "figure.run", description: "Chasing marquee light sprint", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 20, name: "Cross", icon: "plus", description: "Crosshair expanding along pressed row and column", supportsColor: true, supportsSpeed: true, supportsDirection: false),
    LightingEffect(id: 23, name: "Custom", icon: "paintpalette.fill", description: "Individual per-key customized illumination", supportsColor: true, supportsSpeed: false, supportsDirection: false),
    LightingEffect(id: 21, name: "Turn Off", icon: "power", description: "Disable all RGB backlight", supportsColor: false, supportsSpeed: false, supportsDirection: false)
]

public struct ColorPreset: Identifiable {
    public let id: Int
    public let name: String
    public let color: Color
    public let r: UInt8
    public let g: UInt8
    public let b: UInt8
}

public let colorPresets: [ColorPreset] = [
    ColorPreset(id: 0, name: "Red", color: .red, r: 255, g: 0, b: 0),
    ColorPreset(id: 1, name: "Green", color: .green, r: 0, g: 255, b: 0),
    ColorPreset(id: 2, name: "Blue", color: .blue, r: 0, g: 0, b: 255),
    ColorPreset(id: 3, name: "Yellow", color: .yellow, r: 255, g: 255, b: 0),
    ColorPreset(id: 4, name: "Purple", color: .purple, r: 255, g: 0, b: 255),
    ColorPreset(id: 5, name: "Cyan", color: .cyan, r: 0, g: 255, b: 255),
    ColorPreset(id: 6, name: "White", color: .white, r: 255, g: 255, b: 255),
    ColorPreset(id: 7, name: "Rainbow", color: .orange, r: 255, g: 128, b: 0)
]

public class RoninDeviceManager: ObservableObject {
    public static let shared = RoninDeviceManager()

    @Published public var isConnected: Bool = false
    @Published public var isDongleConnected: Bool = false
    @Published public var deviceName: String = "Scanning for keyboard..."
    @Published public var connectionMode: String = "2.4G Wireless"
    @Published public var firmwareVersion: String = "v0.0.8"
    @Published public var batteryLevel: Int = 0 // Only written after ADC calibration confirmed
    @Published public var isBatteryLoading: Bool = false
    @Published public var vendorIdHex: String = "0x1A2C"
    @Published public var productIdHex: String = "0x8FF0"

    // Lighting state
    @Published public var currentEffectId: Int = 1 // Default to Flow
    @Published public var brightness: Int = 5       // 1 - 5
    @Published public var speed: Int = 3            // 1 - 5
    @Published public var selectedPreset: Int = 7   // Rainbow default
    @Published public var customColor: Color = Color(red: 0.0, green: 0.5, blue: 1.0)
    @Published public var autoApply: Bool = true

    // Performance / Settings state
    @Published public var fnMode: Int = 1           // 0: Hold FN, 1: Press once to switch (Toggle)
    @Published public var sleepLevel: Int = 1       // 1: 2m/30m, 2: 15m/40m, 3: 30m/60m, 4: Never
    @Published public var responseLevel: Int = 1    // 1: 2-3ms, 2: 4-5ms, 3: 6-7ms
    @Published public var statusMessage: String = "Ready"

    private var hidManager: IOHIDManager?
    private var targetDevice: IOHIDDevice?
    private var hasSyncedInitially: Bool = false
    private var lastResponseTime: Date = Date.distantPast
    private var heartbeatTimer: Timer?
    private var hundredHoldTimer: Timer?
    private let queue = DispatchQueue(label: "com.evofox.ronin.hid", qos: .userInitiated)

    private init() {
        setupHIDManager()
    }

    deinit {
        heartbeatTimer?.invalidate()
        hundredHoldTimer?.invalidate()
        if let manager = hidManager {
            IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        }
    }
    private func setupHIDManager() {
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        IOHIDManagerSetDeviceMatching(manager, nil)
        
        let context = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())

        IOHIDManagerRegisterDeviceMatchingCallback(manager, { context, result, sender, device in
            guard let context = context else { return }
            let this = Unmanaged<RoninDeviceManager>.fromOpaque(context).takeUnretainedValue()
            this.handleDeviceAttached(device: device)
        }, context)

        IOHIDManagerRegisterDeviceRemovalCallback(manager, { context, result, sender, device in
            guard let context = context else { return }
            let this = Unmanaged<RoninDeviceManager>.fromOpaque(context).takeUnretainedValue()
            this.handleDeviceRemoved(device: device)
        }, context)

        IOHIDManagerRegisterInputReportCallback(manager, { context, result, sender, type, reportID, report, reportLength in
            guard let context = context else { return }
            let this = Unmanaged<RoninDeviceManager>.fromOpaque(context).takeUnretainedValue()
            this.handleInputReport(report: report, length: reportLength)
        }, context)

        IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue)
        _ = IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        self.hidManager = manager

        scanDevices()

        // Start periodic watchdog heartbeat to verify physical keyboard is actually powered on
        let timer = Timer(timeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.checkHeartbeat()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.heartbeatTimer = timer
    }

    public func touchResponseTime() {
        self.lastResponseTime = Date()
    }

    private func checkHeartbeat() {
        guard let dev = targetDevice else {
            if isConnected || isDongleConnected {
                DispatchQueue.main.async {
                    self.isConnected = false
                    self.isDongleConnected = false
                    self.batteryLevel = 0
                }
            }
            return
        }

        let pid = (IOHIDDeviceGetProperty(dev, kIOHIDProductIDKey as CFString) as? Int) ?? 0
        let isWireless = (pid == 0x8FF0)
        let elapsed = Date().timeIntervalSince(lastResponseTime)

        // If wireless dongle is plugged in, but physical keyboard hasn't responded for over 2.0 seconds:
        if isWireless && elapsed > 2.0 {
            if isConnected {
                DispatchQueue.main.async {
                    self.isConnected = false
                    self.isBatteryLoading = false
                    self.batteryLevel = 0
                    self.hundredHoldTimer?.invalidate()
                    self.hundredHoldTimer = nil
                    self.statusMessage = "Dongle Active • Keyboard Switched Off"
                    self.hasSyncedInitially = false
                }
            }
        }

        // Send handshake query to poll keyboard battery and link
        queryDeviceStatus()
    }

    public func refreshBattery() {
        DispatchQueue.main.async {
            self.hundredHoldTimer?.invalidate()
            self.hundredHoldTimer = nil
            self.batteryLevel = 0
            self.isBatteryLoading = true
        }
        queryDeviceStatus()
    }

    public func scanDevices() {
        guard let manager = hidManager else { return }
        guard let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> else {
            DispatchQueue.main.async {
                self.isConnected = false
                self.isDongleConnected = false
                self.deviceName = "Keyboard Not Found"
            }
            return
        }

        for dev in devices {
            if isRoninDevice(dev) {
                targetDevice = dev
                let pid = (IOHIDDeviceGetProperty(dev, kIOHIDProductIDKey as CFString) as? Int) ?? 0
                self.lastResponseTime = Date()
                DispatchQueue.main.async {
                    self.isDongleConnected = true
                    self.deviceName = "EvoFox Ronin Wireless TKL"
                    self.connectionMode = (pid == 0xA157) ? "USB Wired" : "2.4G Wireless"
                    self.productIdHex = String(format: "0x%04X", pid)
                    if pid == 0xA157 {
                        self.isConnected = true
                        self.statusMessage = "Wired Link Active"
                    } else {
                        self.statusMessage = "Dongle Active • Awaiting Keyboard"
                    }
                }
                queryDeviceStatus()
                return
            }
        }

        DispatchQueue.main.async {
            self.isConnected = false
            self.isDongleConnected = false
            self.deviceName = "Keyboard Not Found"
            self.statusMessage = "Disconnected"
        }
    }

    private func isRoninDevice(_ dev: IOHIDDevice) -> Bool {
        let vid = (IOHIDDeviceGetProperty(dev, kIOHIDVendorIDKey as CFString) as? Int) ?? 0
        let pid = (IOHIDDeviceGetProperty(dev, kIOHIDProductIDKey as CFString) as? Int) ?? 0
        let up = (IOHIDDeviceGetProperty(dev, kIOHIDPrimaryUsagePageKey as CFString) as? Int) ?? 0
        let u = (IOHIDDeviceGetProperty(dev, kIOHIDPrimaryUsageKey as CFString) as? Int) ?? 0

        // Target: Vendor 0x1A2C, Product 0x8FF0 (2.4G) or 0xA157 (Wired), UsagePage 0xFF02, Usage 0x0002
        if vid == 0x1A2C && (pid == 0x8FF0 || pid == 0xA157) {
            if up == 0xFF02 && u == 0x0002 {
                return true
            }
            // Fallback for devices where primary usage page isn't set on root
            if (up & 0xFF00) == 0xFF00 {
                return true
            }
        }
        return false
    }

    private func handleDeviceAttached(device: IOHIDDevice) {
        if isRoninDevice(device) {
            targetDevice = device
            let pid = (IOHIDDeviceGetProperty(device, kIOHIDProductIDKey as CFString) as? Int) ?? 0
            self.lastResponseTime = Date()
            DispatchQueue.main.async {
                self.isDongleConnected = true
                self.deviceName = "EvoFox Ronin Wireless TKL"
                self.connectionMode = (pid == 0xA157) ? "USB Wired" : "2.4G Wireless"
                self.productIdHex = String(format: "0x%04X", pid)
                self.isBatteryLoading = true
                self.batteryLevel = 0
                if pid == 0xA157 {
                    self.isConnected = true
                    self.statusMessage = "Wired Link Active"
                } else {
                    self.statusMessage = "Dongle Active • Awaiting Keyboard"
                }
            }
            queryDeviceStatus()
        }
    }

    private func handleDeviceRemoved(device: IOHIDDevice) {
        if targetDevice == device {
            targetDevice = nil
            DispatchQueue.main.async {
                self.isConnected = false
                self.isDongleConnected = false
                self.batteryLevel = 0
                self.isBatteryLoading = false
                self.hundredHoldTimer?.invalidate()
                self.hundredHoldTimer = nil
                self.deviceName = "Keyboard Disconnected"
                self.statusMessage = "Disconnected"
                self.hasSyncedInitially = false
            }
        }
    }

    public func queryDeviceStatus() {
        queue.async {
            guard let dev = self.targetDevice else {
                self.scanDevices()
                return
            }
            var pkt = [UInt8](repeating: 0, count: 64)
            pkt[0] = 0xAA
            pkt[1] = 0x55
            pkt[2] = 0xCC
            pkt[3] = 0x33
            pkt[4] = 0x0E // Status / battery query
            IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &pkt, 64)
        }
    }

    private func handleInputReport(report: UnsafeMutablePointer<UInt8>, length: CFIndex) {
        // Status response: AA 55 CC 33 0E [batt] [charge] [0] [vid_lo] [vid_hi] [pid_lo] [pid_hi] [fw_lo] [fw_hi] [mode-1] [color] [bright-1] [speed-1] ...
        if length >= 18 && report[0] == 0xAA && report[1] == 0x55 && report[2] == 0xCC && report[3] == 0x33 && report[4] == 0x0E {
            let batt = Int(report[5])
            let fwLo = report[12]
            let fwHi = report[13]
            // In SF09 firmware, report[14] >= 20 (0x14) indicates Custom Per-Key Mode (effectId 23)
            let curMode = (report[14] >= 20) ? 23 : (Int(report[14]) + 1)
            let curColor = Int(report[15])
            let curBright = Int(report[16]) + 1
            let curSpeed = Int(report[17]) + 1

            let fwStr = String(format: "v%d.%d.%d", (fwLo >> 4) & 0x0F, fwLo & 0x0F, 10 * Int((fwHi >> 4) & 0x0F) + Int(fwHi & 0x0F))
            DispatchQueue.main.async {
                if batt > 0 {
                    self.lastResponseTime = Date()
                    self.isConnected = true

                    // --- ABSOLUTE ZERO-PRESUMPTION BATTERY ENGINE ---
                    if batt < 100 {
                        // True measured ADC value from keyboard hardware (e.g. 74%)
                        self.hundredHoldTimer?.invalidate()
                        self.hundredHoldTimer = nil
                        self.isBatteryLoading = false
                        self.batteryLevel = batt
                    } else {
                        // batt == 100: Microcontroller POST boot register is 100!
                        // NEVER show 100 immediately! Always display READING... and probe for 8s.
                        if self.batteryLevel != 100 {
                            self.isBatteryLoading = true
                            self.batteryLevel = 0

                            if self.hundredHoldTimer == nil {
                                // Probe repeatedly to catch the moment ADC completes
                                for sec in [0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0, 6.0, 7.0] {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + sec) { [weak self] in
                                        guard let self = self, self.isBatteryLoading else { return }
                                        self.queryDeviceStatus()
                                    }
                                }

                                // Only if 8 full seconds of persistent 100 elapsed do we confirm it is genuinely 100% full
                                self.hundredHoldTimer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: false) { [weak self] _ in
                                    DispatchQueue.main.async {
                                        guard let self = self else { return }
                                        if self.isBatteryLoading {
                                            self.batteryLevel = 100
                                            self.isBatteryLoading = false
                                            self.hundredHoldTimer = nil
                                        }
                                    }
                                }
                            }
                        }
                    }
                    // --- END BATTERY ENGINE ---

                    if !fwStr.isEmpty && fwStr != "v0.0.0" {
                        self.firmwareVersion = fwStr
                    }
                    if self.statusMessage.contains("Switched Off") || self.statusMessage.contains("Awaiting") || self.statusMessage == "Ready" || self.statusMessage == "Disconnected" {
                        self.statusMessage = (self.connectionMode == "USB Wired") ? "Ready • Wired Link Active" : "Ready • Wireless Link Active"
                    }
                    if !self.hasSyncedInitially {
                        self.hasSyncedInitially = true
                        if curMode >= 1 && curMode <= 23 {
                            self.currentEffectId = curMode
                        }
                        if curColor >= 0 && curColor <= 7 {
                            self.selectedPreset = curColor
                        }
                        if curBright >= 1 && curBright <= 5 {
                            self.brightness = curBright
                        }
                        if curSpeed >= 1 && curSpeed <= 5 {
                            self.speed = curSpeed
                        }
                        ProfileManager.shared.syncWithHardware(mode: curMode, preset: curColor, brightness: curBright, speed: curSpeed)
                    }
                } else {
                    // Wireless dongle returned 0 battery -> Physical keyboard is turned off
                    self.isConnected = false
                    self.batteryLevel = 0
                    self.isBatteryLoading = false
                    self.hundredHoldTimer?.invalidate()
                    self.hundredHoldTimer = nil
                    self.statusMessage = "Dongle Active • Keyboard Switched Off"
                    self.hasSyncedInitially = false
                }
            }
        }
    }

    private func findClosestPresetIndex(color: Color) -> Int {
        guard let srgb = NSColor(color).usingColorSpace(.deviceRGB) else { return 0 }
        let cr = Double(srgb.redComponent * 255)
        let cg = Double(srgb.greenComponent * 255)
        let cb = Double(srgb.blueComponent * 255)

        var bestDist = Double.infinity
        var bestIndex = 0
        for p in colorPresets where p.id < 7 {
            let dr = Double(p.r) - cr
            let dg = Double(p.g) - cg
            let db = Double(p.b) - cb
            let dist = dr * dr + dg * dg + db * db
            if dist < bestDist {
                bestDist = dist
                bestIndex = p.id
            }
        }
        return bestIndex
    }

    public func applyLighting() {
        let effect = currentEffectId
        let br = max(0, min(4, brightness - 1))
        let sp = max(0, min(4, speed - 1))
        var preset = selectedPreset
        if preset >= 8 {
            preset = findClosestPresetIndex(color: customColor)
        }

        queue.async {
            guard let dev = self.targetDevice else {
                DispatchQueue.main.async { self.statusMessage = "Device not connected" }
                return
            }

            var pkt = [UInt8](repeating: 0, count: 64)
            pkt[0] = 0xAA
            pkt[1] = 0x55
            pkt[2] = 0xCC
            pkt[3] = 0x33

            if effect == 21 {
                // Turn off lighting command
                pkt[4] = 5
                pkt[5] = 1
            } else {
                pkt[4] = 7 // CMD_SET_LIGHT_MODE
                pkt[5] = UInt8(effect - 1)
                pkt[6] = UInt8(br)
                pkt[7] = UInt8(sp)
                pkt[8] = 0 // Direction
                pkt[9] = UInt8(preset)
            }

            let ret = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &pkt, 64)

            DispatchQueue.main.async {
                if ret == kIOReturnSuccess {
                    let name = allLightingEffects.first(where: { $0.id == effect })?.name ?? "Effect"
                    self.statusMessage = "Applied: \(name) (Brightness \(br + 1), Speed \(sp + 1))"
                } else {
                    self.statusMessage = "Send failed (code \(ret))"
                }
            }
        }
    }

    public func applyPerformanceSettings() {
        let fn = fnMode
        let sleep = sleepLevel
        let resp = responseLevel

        queue.async {
            guard let dev = self.targetDevice else { return }

            // 1. FN Layer Mode: AA 55 CC 33 10 [0 or 1]
            var fnPkt = [UInt8](repeating: 0, count: 64)
            fnPkt[0] = 0xAA; fnPkt[1] = 0x55; fnPkt[2] = 0xCC; fnPkt[3] = 0x33
            fnPkt[4] = 16 // 0x10
            fnPkt[5] = UInt8(fn) // 0: Hold, 1: Switch
            IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &fnPkt, 64)
            usleep(25000)

            // 2. Sleep Level: AA 55 CC 33 0C [1..4]
            var sleepPkt = [UInt8](repeating: 0, count: 64)
            sleepPkt[0] = 0xAA; sleepPkt[1] = 0x55; sleepPkt[2] = 0xCC; sleepPkt[3] = 0x33
            sleepPkt[4] = 12 // 0x0C
            sleepPkt[5] = UInt8(max(1, min(4, sleep)))
            IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &sleepPkt, 64)
            usleep(25000)

            // 3. Response Level: AA 55 CC 33 0D [1..3]
            var respPkt = [UInt8](repeating: 0, count: 64)
            respPkt[0] = 0xAA; respPkt[1] = 0x55; respPkt[2] = 0xCC; respPkt[3] = 0x33
            respPkt[4] = 13 // 0x0D
            respPkt[5] = UInt8(max(1, min(3, resp)))
            let ret = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &respPkt, 64)

            DispatchQueue.main.async {
                if ret == kIOReturnSuccess {
                    self.statusMessage = "Hardware settings saved successfully!"
                } else {
                    self.statusMessage = "Error saving settings (code \(ret))"
                }
            }
        }
    }

    public func restoreFactorySettings() {
        queue.async {
            guard let dev = self.targetDevice else { return }

            // Factory Reset: AA 55 CC 33 08
            var resetPkt = [UInt8](repeating: 0, count: 64)
            resetPkt[0] = 0xAA; resetPkt[1] = 0x55; resetPkt[2] = 0xCC; resetPkt[3] = 0x33
            resetPkt[4] = 8 // 0x08
            let ret = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &resetPkt, 64)

            DispatchQueue.main.async {
                if ret == kIOReturnSuccess {
                    self.currentEffectId = 1
                    self.brightness = 5
                    self.speed = 3
                    self.selectedPreset = 7
                    self.fnMode = 1
                    self.sleepLevel = 1
                    self.responseLevel = 1
                    self.statusMessage = "Factory settings restored!"
                }
            }
        }
    }

    public func remapKey(index: Int, layer: Int, hidCode: UInt8) {
        queue.async {
            guard let dev = self.targetDevice else { return }
            var pkt = [UInt8](repeating: 0, count: 64)
            pkt[0] = 0xAA
            pkt[1] = 0x55
            pkt[2] = 0xCC
            pkt[3] = 0x33
            pkt[4] = 4 // CMD_SET_KEY
            pkt[5] = UInt8(layer + 1)
            pkt[6] = UInt8(index)
            pkt[7] = hidCode
            let ret = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &pkt, 64)
            DispatchQueue.main.async {
                if ret == kIOReturnSuccess {
                    self.statusMessage = "Key \(index) remapped!"
                }
            }
        }
    }

    public func applyCustomPerKeyLighting(keyColors: [Int: (r: UInt8, g: UInt8, b: UInt8)]) {
        let br = max(0, min(4, brightness - 1))
        // Linear brightness multiplier for custom buffer (Level 1: 20% .. Level 5: 100%)
        let brightnessScale = Double(br + 1) / 5.0

        queue.async {
            guard let dev = self.targetDevice else { return }

            var rgbBuffer = [UInt8](repeating: 0, count: 600)
            for (keyIndex, color) in keyColors {
                if keyIndex * 3 + 2 < 600 {
                    let scaledR = UInt8(min(255, max(0, Int(round(Double(color.r) * brightnessScale)))))
                    let scaledG = UInt8(min(255, max(0, Int(round(Double(color.g) * brightnessScale)))))
                    let scaledB = UInt8(min(255, max(0, Int(round(Double(color.b) * brightnessScale)))))
                    rgbBuffer[keyIndex * 3 + 0] = scaledR
                    rgbBuffer[keyIndex * 3 + 1] = scaledG
                    rgbBuffer[keyIndex * 3 + 2] = scaledB
                }
            }

            for pass in 0..<2 {
                var initPkt = [UInt8](repeating: 0, count: 64)
                initPkt[0] = 0xAA; initPkt[1] = 0x55; initPkt[2] = 0xCC; initPkt[3] = 0x33; initPkt[4] = 11
                IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &initPkt, 64)
                usleep(10000)

                var offset = 0
                for chunk in 0..<6 {
                    var chunkPkt = [UInt8](repeating: 0, count: 64)
                    chunkPkt[0] = 0xAA
                    chunkPkt[1] = 0x55
                    chunkPkt[2] = 0xCC
                    chunkPkt[3] = 0x33
                    chunkPkt[4] = UInt8(246 + chunk)
                    for i in 0..<54 {
                        if offset + i < rgbBuffer.count {
                            chunkPkt[5 + i] = rgbBuffer[offset + i]
                        }
                    }
                    offset += 54
                    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &chunkPkt, 64)
                    usleep(2000)
                }
                if pass == 0 { usleep(100000) }
            }

            // Commit packet
            var commitPkt = [UInt8](repeating: 0, count: 64)
            commitPkt[0] = 0xAA; commitPkt[1] = 0x55; commitPkt[2] = 0xCC; commitPkt[3] = 0x33; commitPkt[4] = 10
            IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &commitPkt, 64)
            usleep(10000)

            // Switch active mode to 23 (Custom) with hardware brightness
            var modePkt = [UInt8](repeating: 0, count: 64)
            modePkt[0] = 0xAA; modePkt[1] = 0x55; modePkt[2] = 0xCC; modePkt[3] = 0x33
            modePkt[4] = 7
            modePkt[5] = 22 // 23 - 1
            modePkt[6] = UInt8(br)
            IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &modePkt, 64)
            usleep(50000)

            // Activate per-key display
            var actPkt = [UInt8](repeating: 0, count: 64)
            actPkt[0] = 0xAA; actPkt[1] = 0x55; actPkt[2] = 0xCC; actPkt[3] = 0x33; actPkt[4] = 11
            let ret = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &actPkt, 64)

            DispatchQueue.main.async {
                if ret == kIOReturnSuccess {
                    self.currentEffectId = 23
                    self.statusMessage = "Custom per-key lighting written to keyboard!"
                } else {
                    self.statusMessage = "Failed to write per-key lighting"
                }
            }
        }
    }
}
