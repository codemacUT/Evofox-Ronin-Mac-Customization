#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDDevice.h>
#include <IOKit/hid/IOHIDKeys.h>

int main() {
    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    if (!manager) {
        printf("Failed to create manager\n");
        return 1;
    }

    CFMutableDictionaryRef match = CFDictionaryCreateMutable(kCFAllocatorDefault, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    int vid = 0x1A2C;
    int pid = 0x8FF0;
    int usagePage = 0xFF02;
    int usage = 0x0002;
    CFNumberRef nVid = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &vid);
    CFNumberRef nPid = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &pid);
    CFNumberRef nUp = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &usagePage);
    CFNumberRef nU = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &usage);

    CFDictionarySetValue(match, CFSTR(kIOHIDVendorIDKey), nVid);
    CFDictionarySetValue(match, CFSTR(kIOHIDProductIDKey), nPid);
    CFDictionarySetValue(match, CFSTR(kIOHIDDeviceUsagePageKey), nUp);
    CFDictionarySetValue(match, CFSTR(kIOHIDDeviceUsageKey), nU);

    IOHIDManagerSetDeviceMatching(manager, match);
    IOReturn ret = IOHIDManagerOpen(manager, kIOHIDOptionsTypeNone);
    printf("Manager open: %d\n", ret);

    CFSetRef devSet = IOHIDManagerCopyDevices(manager);
    if (!devSet || CFSetGetCount(devSet) == 0) {
        printf("No matching devices found\n");
        return 1;
    }

    CFIndex count = CFSetGetCount(devSet);
    const void *devices[count];
    CFSetGetValues(devSet, devices);
    IOHIDDeviceRef dev = (IOHIDDeviceRef)devices[0];

    CFTypeRef maxOut = IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDMaxOutputReportSizeKey));
    if (maxOut) {
        int maxOutSize = 0;
        CFNumberGetValue((CFNumberRef)maxOut, kCFNumberIntType, &maxOutSize);
        printf("Max Output Report Size: %d\n", maxOutSize);
    }

    uint8_t pkt32[32] = {0};
    pkt32[0] = 0xAA;
    pkt32[1] = 0x55;
    pkt32[2] = 0xCC;
    pkt32[3] = 0x33;
    pkt32[4] = 7; // setLightMode
    pkt32[5] = 5; // mode - 1
    pkt32[6] = 4; // brightness 5 - 1
    pkt32[7] = 2; // speed 3 - 1
    pkt32[8] = 0; // direction
    pkt32[9] = 1; // colorindex: 1 = Red

    IOReturn r = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, pkt32, sizeof(pkt32));
    printf("IOHIDDeviceSetReport (32 bytes, reportID=0): 0x%x\n", r);

    return 0;
}
