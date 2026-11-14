import Foundation
import IOKit
import IOKit.hid

var gotReport = false

let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
IOHIDManagerSetDeviceMatching(manager, nil)

IOHIDManagerRegisterInputReportCallback(manager, { context, result, sender, type, reportID, report, reportLength in
    print("Swift got report! len=\(reportLength), byte0=\(report[0])")
    gotReport = true
}, nil)

IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue)
_ = IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone))

if let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> {
    for dev in devices {
        let vid = (IOHIDDeviceGetProperty(dev, kIOHIDVendorIDKey as CFString) as? Int) ?? 0
        let pid = (IOHIDDeviceGetProperty(dev, kIOHIDProductIDKey as CFString) as? Int) ?? 0
        let up = (IOHIDDeviceGetProperty(dev, kIOHIDPrimaryUsagePageKey as CFString) as? Int) ?? 0
        let u = (IOHIDDeviceGetProperty(dev, kIOHIDPrimaryUsageKey as CFString) as? Int) ?? 0
        if vid == 0x1A2C && pid == 0x8FF0 && up == 0xFF02 && u == 0x0002 {
            var pkt = [UInt8](repeating: 0, count: 64)
            pkt[0] = 0xAA; pkt[1] = 0x55; pkt[2] = 0xCC; pkt[3] = 0x33; pkt[4] = 0x0E
            let ret = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, &pkt, 64)
            print("SetReport ret: \(ret)")
        }
    }
}

CFRunLoopRunInMode(CFRunLoopMode.defaultMode, 1.0, false)
print("Finished! gotReport = \(gotReport)")
