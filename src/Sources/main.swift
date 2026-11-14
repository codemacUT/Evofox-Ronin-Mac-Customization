import SwiftUI
import AppKit
import Combine

class BrightnessSliderMenuItem: NSMenuItem {
    let slider = NSSlider()
    let label = NSTextField(labelWithString: "")

    init(target: AnyObject?, action: Selector) {
        super.init(title: "Brightness", action: nil, keyEquivalent: "")

        let container = NSView(frame: NSRect(x: 0, y: 0, width: 250, height: 36))

        // Sun min icon
        let minIcon = NSImageView(frame: NSRect(x: 14, y: 11, width: 14, height: 14))
        if let img = NSImage(systemSymbolName: "sun.min.fill", accessibilityDescription: nil) {
            minIcon.image = img
            minIcon.contentTintColor = NSColor.secondaryLabelColor
        }
        container.addSubview(minIcon)

        // Stepped 5-level Slider
        slider.frame = NSRect(x: 34, y: 8, width: 130, height: 20)
        slider.minValue = 1
        slider.maxValue = 5
        slider.numberOfTickMarks = 5
        slider.allowsTickMarkValuesOnly = true
        slider.isContinuous = true
        slider.integerValue = RoninDeviceManager.shared.brightness
        slider.target = target
        slider.action = action
        container.addSubview(slider)

        // Sun max icon
        let maxIcon = NSImageView(frame: NSRect(x: 168, y: 10, width: 16, height: 16))
        if let img = NSImage(systemSymbolName: "sun.max.fill", accessibilityDescription: nil) {
            maxIcon.image = img
            maxIcon.contentTintColor = NSColor.labelColor
        }
        container.addSubview(maxIcon)

        // Dynamic Level Label
        label.frame = NSRect(x: 190, y: 9, width: 55, height: 18)
        label.font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .bold)
        label.textColor = NSColor.secondaryLabelColor
        update(level: RoninDeviceManager.shared.brightness)
        container.addSubview(label)

        self.view = container
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(level: Int) {
        slider.integerValue = level
        label.stringValue = "Lvl \(level)"
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var window: NSWindow!
    var statusItem: NSStatusItem!
    private var menu: NSMenu!
    private var brightnessSliderItem: BrightnessSliderMenuItem?
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupAppIcon()
        setupMainMenu()

        let contentView = ContentView()

        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1080, height: 720),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.center()
        window.title = "EvoFox Ronin Customizer"
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.minSize = NSSize(width: 980, height: 650)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: contentView)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        setupMenuBarExtra()

        // Global Command+Q Event Monitor
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.modifierFlags.contains(.command),
               let chars = event.charactersIgnoringModifiers?.lowercased(),
               chars == "q" {
                NSApp.terminate(nil)
                return nil
            }
            return event
        }
    }

    private func setupAppIcon() {
        if let iconUrl = Bundle.main.url(forResource: "logo", withExtension: "png") ?? Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let iconImg = NSImage(contentsOf: iconUrl) {
            NSApp.applicationIconImage = iconImg
        }
    }

    private func setupMainMenu() {
        let mainMenu = NSMenu()
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)

        let appMenu = NSMenu(title: "EvoFox Ronin")
        let quitMenuItem = NSMenuItem(title: "Quit EvoFox Ronin", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        quitMenuItem.keyEquivalentModifierMask = .command
        appMenu.addItem(quitMenuItem)
        appMenuItem.submenu = appMenu

        NSApp.mainMenu = mainMenu
    }

    private func setupMenuBarExtra() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        // Single persistent menu with lazy update delegate
        menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        
        updateStatusItem()

        // Subscribe to device manager telemetry changes
        RoninDeviceManager.shared.$batteryLevel
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.updateStatusItem() }
            .store(in: &cancellables)

        RoninDeviceManager.shared.$isConnected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.updateStatusItem() }
            .store(in: &cancellables)

        RoninDeviceManager.shared.$isBatteryLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.updateStatusItem() }
            .store(in: &cancellables)
    }

    private func updateStatusItem() {
        guard let button = statusItem.button else { return }
        let device = RoninDeviceManager.shared

        if device.isConnected {
            if device.isBatteryLoading || device.batteryLevel <= 0 {
                button.title = " ⌨️ READING..."
            } else {
                button.title = " ⌨️ \(device.batteryLevel)%"
            }
        } else {
            button.title = " ⌨️ OFFLINE"
        }
    }

    // MARK: - NSMenuDelegate
    func menuWillOpen(_ menu: NSMenu) {
        RoninDeviceManager.shared.touchResponseTime()
    }

    func menuDidClose(_ menu: NSMenu) {
        RoninDeviceManager.shared.touchResponseTime()
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let device = RoninDeviceManager.shared
        let profiles = ProfileManager.shared

        // Header Title
        let titleItem = NSMenuItem(title: "EvoFox Ronin Studio // SF09", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)

        // Telemetry Line
        let statusString: String
        if device.isConnected {
            if device.isBatteryLoading || device.batteryLevel <= 0 {
                statusString = "Status: Connected • Calibrating Battery..."
            } else {
                statusString = "Status: Connected • \(device.connectionMode) (\(device.batteryLevel)%)"
            }
        } else {
            statusString = "Status: Standby • Disconnected"
        }
        let statusItem = NSMenuItem(title: statusString, action: nil, keyEquivalent: "")
        statusItem.isEnabled = false
        menu.addItem(statusItem)

        menu.addItem(NSMenuItem.separator())

        // Show Studio Window
        let showWindowItem = NSMenuItem(title: "Open Ronin Studio Deck", action: #selector(showWindow), keyEquivalent: "o")
        showWindowItem.target = self
        menu.addItem(showWindowItem)

        menu.addItem(NSMenuItem.separator())

        // Backlight Brightness Slider (Direct in Menu Bar)
        if device.isConnected {
            let sliderItem = BrightnessSliderMenuItem(target: self, action: #selector(brightnessSliderMoved(_:)))
            self.brightnessSliderItem = sliderItem
            menu.addItem(sliderItem)
            menu.addItem(NSMenuItem.separator())
        }

        // 1. Profiles & Presets Submenu (Placed ABOVE Quick RGB Lighting)
        let profilesMenu = NSMenu()
        for p in profiles.profiles {
            let item = NSMenuItem(title: p.name, action: #selector(quickProfileSelected(_:)), keyEquivalent: "")
            item.representedObject = p
            item.target = self
            if profiles.activeProfileName == p.name {
                item.state = .on
            }
            profilesMenu.addItem(item)
        }
        let profilesParent = NSMenuItem(title: "Profiles & Presets", action: nil, keyEquivalent: "")
        profilesParent.submenu = profilesMenu
        profilesParent.isEnabled = device.isConnected
        menu.addItem(profilesParent)

        // 2. Quick Effects Submenu (Curated Favorite RGB Effects)
        let effectsMenu = NSMenu()
        let quickEffects = [
            (11, "Snow (Drifting Flakes)"),
            (7, "Constant Solid"),
            (8, "Breathing Pulse"),
            (10, "Float (Ambient Glow)"),
            (6, "Kaleidoscope (Prism)"),
            (1, "Flow (Rainbow Wave)"),
            (2, "Starry (Twinkling)"),
            (3, "Ripple (Radial Wave)"),
            (21, "Turn Backlight Off")
        ]
        for (id, name) in quickEffects {
            let item = NSMenuItem(title: name, action: #selector(quickEffectSelected(_:)), keyEquivalent: "")
            item.tag = id
            item.target = self
            if device.currentEffectId == id {
                item.state = .on
            }
            effectsMenu.addItem(item)
        }
        let effectsParent = NSMenuItem(title: "Quick RGB Lighting", action: nil, keyEquivalent: "")
        effectsParent.submenu = effectsMenu
        effectsParent.isEnabled = device.isConnected
        menu.addItem(effectsParent)

        menu.addItem(NSMenuItem.separator())

        // Quit
        let quitItem = NSMenuItem(title: "Quit EvoFox Ronin", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }

    @objc func showWindow() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func brightnessSliderMoved(_ sender: NSSlider) {
        let level = max(1, min(5, sender.integerValue))
        let device = RoninDeviceManager.shared
        if device.brightness != level {
            device.touchResponseTime()
            device.brightness = level
            if device.currentEffectId == 23 || ProfileManager.shared.activeProfileName == "WASD FPS Gamer" {
                if let data = UserDefaults.standard.data(forKey: "ronin_saved_custom_keys"),
                   let keys = try? JSONDecoder().decode([CustomKeyItem].self, from: data) {
                    var keyMap: [Int: (r: UInt8, g: UInt8, b: UInt8)] = [:]
                    for k in keys { keyMap[k.id] = (k.r, k.g, k.b) }
                    device.applyCustomPerKeyLighting(keyColors: keyMap)
                } else {
                    device.applyLighting()
                }
            } else {
                device.applyLighting()
            }
            SkeuoSoundEngine.shared.playSwitchThock()
            brightnessSliderItem?.update(level: level)
        }
    }

    @objc func quickEffectSelected(_ sender: NSMenuItem) {
        let effectId = sender.tag
        let device = RoninDeviceManager.shared
        device.touchResponseTime()
        device.currentEffectId = effectId
        device.applyLighting()
        SkeuoSoundEngine.shared.playSwitchThock()
    }

    @objc func quickProfileSelected(_ sender: NSMenuItem) {
        if let profile = sender.representedObject as? RoninProfile {
            let device = RoninDeviceManager.shared
            device.touchResponseTime()
            ProfileManager.shared.applyProfile(profile, device: device)
            SkeuoSoundEngine.shared.playSwitchThock()
        }
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Keep running in menu bar so user can see battery level even when window is closed
        return false
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
