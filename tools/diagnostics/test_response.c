#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDDevice.h>
#include <IOKit/hid/IOHIDKeys.h>

void inputCallback(void *context, IOReturn result, void *sender, IOHIDReportType type, uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    printf("Input report received: len=%ld, reportID=%u\n", reportLength, reportID);
    printf("Data: ");
    for (int i = 0; i < (reportLength > 24 ? 24 : reportLength); i++) {
        printf("%02X ", report[i]);
    }
    printf("\n");
}

int main() {
    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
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

    IOHIDManagerSetDeviceMatching(manager, match);
    IOHIDManagerOpen(manager, kIOHIDOptionsTypeNone);

    CFSetRef devSet = IOHIDManagerCopyDevices(manager);
    if (!devSet || CFSetGetCount(devSet) == 0) return 1;
    CFIndex count = CFSetGetCount(devSet);
    const void *devices[count];
    CFSetGetValues(devSet, devices);
    IOHIDDeviceRef dev = (IOHIDDeviceRef)devices[0];

    uint8_t inBuf[64];
    IOHIDDeviceRegisterInputReportCallback(dev, inBuf, sizeof(inBuf), inputCallback, NULL);
    IOHIDDeviceScheduleWithRunLoop(dev, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);

    // Query status packet: AA 55 CC 33 0E
    uint8_t pkt[64] = {0};
    pkt[0] = 0xAA;
    pkt[1] = 0x55;
    pkt[2] = 0xCC;
    pkt[3] = 0x33;
    pkt[4] = 0x0E; // Status / battery query

    printf("Sending status query AA 55 CC 33 0E...\n");
    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, pkt, 64);

    // Run the runloop for 500ms to receive response
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false);

    return 0;
}
