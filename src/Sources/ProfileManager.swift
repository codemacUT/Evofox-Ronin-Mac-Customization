import Foundation
import SwiftUI
import AppKit

public struct RoninProfile: Identifiable, Codable, Equatable {
    public var id: UUID = UUID()
    public var name: String
    public var effectId: Int
    public var brightness: Int
    public var speed: Int
    public var preset: Int
    public var customHexColor: String
    public var customKeys: [CustomKeyItem]?
    public var createdDate: Date = Date()
    
    public init(
        name: String,
        effectId: Int,
        brightness: Int,
        speed: Int,
        preset: Int,
        customHexColor: String = "#00E5FF",
        customKeys: [CustomKeyItem]? = nil
    ) {
        self.name = name
        self.effectId = effectId
        self.brightness = brightness
        self.speed = speed
        self.preset = preset
        self.customHexColor = customHexColor
        self.customKeys = customKeys
    }
}

public class ProfileManager: ObservableObject {
    public static let shared = ProfileManager()
    
    @Published public var profiles: [RoninProfile] = []
    @Published public var activeProfileName: String = "Factory Default"
    
    private let profilesKey = "com.evofox.ronin.savedProfiles"
    private let activeProfileKey = "com.evofox.ronin.activeProfileName"
    
    private init() {
        loadProfiles()
    }
    
    public func loadProfiles() {
        if let data = UserDefaults.standard.data(forKey: profilesKey),
           let decoded = try? JSONDecoder().decode([RoninProfile].self, from: data),
           !decoded.isEmpty {
            self.profiles = decoded
            // Only provide default keys if WASD FPS Gamer exists but has no customKeys saved yet
            if let idx = self.profiles.firstIndex(where: { $0.name == "WASD FPS Gamer" }) {
                if self.profiles[idx].customKeys == nil || self.profiles[idx].customKeys?.isEmpty == true {
                    self.profiles[idx].customKeys = CustomKeyItem.wasdGamerKeysList()
                }
            }
        } else {
            // Default Factory Built-in Profiles
            self.profiles = [
                RoninProfile(name: "Factory Default", effectId: 1, brightness: 5, speed: 3, preset: 7),
                RoninProfile(name: "Cyberpunk Neon", effectId: 5, brightness: 5, speed: 4, preset: 4),
                RoninProfile(name: "WASD FPS Gamer", effectId: 23, brightness: 5, speed: 3, preset: 0, customKeys: CustomKeyItem.wasdGamerKeysList()),
                RoninProfile(name: "Late Night Stealth", effectId: 7, brightness: 1, speed: 1, preset: 3)
            ]
            saveProfiles()
        }

        if let savedActive = UserDefaults.standard.string(forKey: activeProfileKey),
           self.profiles.contains(where: { $0.name == savedActive }) {
            self.activeProfileName = savedActive
        }
    }
    
    public func saveProfiles() {
        if let encoded = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(encoded, forKey: profilesKey)
        }
    }
    
    public func syncWithHardware(mode: Int, preset: Int, brightness: Int, speed: Int) {
        DispatchQueue.main.async {
            // 1. If mode is 23 (Custom per-key matrix / WASD Gamer)
            if mode == 23 {
                if let activeP = self.profiles.first(where: { $0.name == self.activeProfileName }), activeP.effectId == 23 {
                    // Keep user's active custom profile
                    return
                } else if let wasdProfile = self.profiles.first(where: { $0.name == "WASD FPS Gamer" }) {
                    self.activeProfileName = wasdProfile.name
                    UserDefaults.standard.set(self.activeProfileName, forKey: self.activeProfileKey)
                    return
                }
            }

            // 2. If user already had a selected profile (not Factory Default), check if it matches mode
            if self.activeProfileName != "Factory Default",
               let activeP = self.profiles.first(where: { $0.name == self.activeProfileName }) {
                if activeP.effectId == mode {
                    return
                }
            }

            // 3. Check if a saved preset or custom profile matches this hardware mode and preset
            if let matching = self.profiles.first(where: { $0.name != "Factory Default" && $0.effectId == mode && ($0.preset == preset || preset == 7) }) {
                self.activeProfileName = matching.name
                UserDefaults.standard.set(self.activeProfileName, forKey: self.activeProfileKey)
                return
            }

            // 4. Otherwise, update Factory Default to display the actual selected hardware effect module!
            if let idx = self.profiles.firstIndex(where: { $0.name == "Factory Default" }) {
                self.profiles[idx].effectId = (mode == 21) ? 1 : mode
                self.profiles[idx].preset = preset
                self.profiles[idx].brightness = brightness
                self.profiles[idx].speed = speed
            }
            if self.activeProfileName == "Factory Default" {
                UserDefaults.standard.set(self.activeProfileName, forKey: self.activeProfileKey)
            }
        }
    }

    public func applyProfile(_ profile: RoninProfile, device: RoninDeviceManager) {
        activeProfileName = profile.name
        UserDefaults.standard.set(profile.name, forKey: activeProfileKey)
        device.currentEffectId = profile.effectId
        device.brightness = profile.brightness
        device.speed = profile.speed
        device.selectedPreset = profile.preset
        
        let keys = profile.customKeys ?? (profile.name == "WASD FPS Gamer" || profile.effectId == 23 ? CustomKeyItem.wasdGamerKeysList() : nil)
        
        // If profile has custom keys, persist them to both storage keys
        if let keys = keys, !keys.isEmpty {
            if let encoded = try? JSONEncoder().encode(keys) {
                UserDefaults.standard.set(encoded, forKey: "ronin_saved_custom_keys")
                UserDefaults.standard.set(encoded, forKey: "com.evofox.ronin.customKeys")
            }
        }
        
        if profile.effectId == 23 || profile.name == "WASD FPS Gamer" {
            var keyColorMap: [Int: (r: UInt8, g: UInt8, b: UInt8)] = [:]
            let keyItems = keys ?? CustomKeyItem.wasdGamerKeysList()
            for item in keyItems {
                keyColorMap[item.id] = (item.r, item.g, item.b)
            }
            device.applyCustomPerKeyLighting(keyColors: keyColorMap)
        } else {
            device.applyLighting()
        }
        
        SkeuoSoundEngine.shared.playSuccessChime()
    }
    
    public func saveCurrentAsProfile(name: String, device: RoninDeviceManager, customKeys: [CustomKeyItem]? = nil) {
        var keysToSave = customKeys
        if keysToSave == nil {
            if let data = UserDefaults.standard.data(forKey: "com.evofox.ronin.customKeys"),
               let decoded = try? JSONDecoder().decode([CustomKeyItem].self, from: data) {
                keysToSave = decoded
            }
        }
        
        let targetEffectId = (keysToSave != nil && !keysToSave!.isEmpty) ? 23 : device.currentEffectId
        let newProfile = RoninProfile(
            name: name,
            effectId: targetEffectId,
            brightness: device.brightness,
            speed: device.speed,
            preset: device.selectedPreset,
            customKeys: keysToSave
        )
        
        // Replace if exists, or append
        if let idx = profiles.firstIndex(where: { $0.name == name }) {
            profiles[idx] = newProfile
        } else {
            profiles.append(newProfile)
        }
        activeProfileName = name
        UserDefaults.standard.set(name, forKey: activeProfileKey)
        saveProfiles()
        
        // Also persist keysToSave to UserDefaults
        if let keys = keysToSave, !keys.isEmpty {
            if let encoded = try? JSONEncoder().encode(keys) {
                UserDefaults.standard.set(encoded, forKey: "ronin_saved_custom_keys")
                UserDefaults.standard.set(encoded, forKey: "com.evofox.ronin.customKeys")
            }
        }
        
        SkeuoSoundEngine.shared.playSuccessChime()
    }
    
    public func deleteProfile(named name: String) {
        profiles.removeAll(where: { $0.name == name })
        saveProfiles()
    }
    
    public func exportProfile(_ profile: RoninProfile) {
        let savePanel = NSSavePanel()
        savePanel.title = "Export Ronin Hardware Profile"
        savePanel.nameFieldStringValue = "\(profile.name.lowercased().replacingOccurrences(of: " ", with: "-")).ronin"
        savePanel.allowedContentTypes = []
        savePanel.canCreateDirectories = true
        
        savePanel.begin { result in
            if result == .OK, let url = savePanel.url {
                let encoder = JSONEncoder()
                encoder.outputFormatting = .prettyPrinted
                if let data = try? encoder.encode(profile) {
                    try? data.write(to: url)
                    SkeuoSoundEngine.shared.playSuccessChime()
                }
            }
        }
    }
    
    public func importProfile(device: RoninDeviceManager) {
        let openPanel = NSOpenPanel()
        openPanel.title = "Import Ronin Hardware Profile"
        openPanel.canChooseFiles = true
        openPanel.canChooseDirectories = false
        openPanel.allowsMultipleSelection = false
        
        openPanel.begin { result in
            if result == .OK, let url = openPanel.url,
               let data = try? Data(contentsOf: url),
               let profile = try? JSONDecoder().decode(RoninProfile.self, from: data) {
                
                DispatchQueue.main.async {
                    if let idx = self.profiles.firstIndex(where: { $0.name == profile.name }) {
                        self.profiles[idx] = profile
                    } else {
                        self.profiles.append(profile)
                    }
                    self.saveProfiles()
                    self.applyProfile(profile, device: device)
                }
            }
        }
    }
}
