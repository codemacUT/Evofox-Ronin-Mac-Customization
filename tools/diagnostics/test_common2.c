#include <stdio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

static int gotReport = 0;
void inCallback(void *context, IOReturn result, void *sender, IOHIDReportType type, uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    printf("Got report! len=%ld, byte0=0x%02x\n", reportLength, report[0]);
    gotReport = 1;
}

int main() {
    IOHIDManagerRef mgr = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    CFMutableDictionaryRef match = CFDictionaryCreateMutable(kCFAllocatorDefault, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    int vid = 0x1A2C, pid = 0x8FF0, up = 0xFF02, u = 0x0002;
    CFNumberRef nVid = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &vid);
    CFNumberRef nPid = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &pid);
    CFNumberRef nUp = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &up);
    CFNumberRef nU = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &u);
    CFDictionarySetValue(match, CFSTR(kIOHIDVendorIDKey), nVid);
    CFDictionarySetValue(match, CFSTR(kIOHIDProductIDKey), nPid);
    CFDictionarySetValue(match, CFSTR(kIOHIDDeviceUsagePageKey), nUp);
    CFDictionarySetValue(match, CFSTR(kIOHIDDeviceUsageKey), nU);

    IOHIDManagerSetDeviceMatching(mgr, match);
    IOHIDManagerRegisterInputReportCallback(mgr, inCallback, NULL);
    IOHIDManagerScheduleWithRunLoop(mgr, CFRunLoopGetCurrent(), kCFRunLoopCommonModes);
    IOHIDManagerOpen(mgr, kIOHIDOptionsTypeNone);

    CFSetRef devSet = IOHIDManagerCopyDevices(mgr);
    if (!devSet || CFSetGetCount(devSet) == 0) {
        printf("No devices\n");
        return 1;
    }
    const void *devices[1];
    CFSetGetValues(devSet, devices);
    IOHIDDeviceRef dev = (IOHIDDeviceRef)devices[0];

    uint8_t pkt[64] = {0xAA, 0x55, 0xCC, 0x33, 0x0E};
    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, pkt, 64);

    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false);
    printf("Result gotReport = %d\n", gotReport);
    return 0;
}
