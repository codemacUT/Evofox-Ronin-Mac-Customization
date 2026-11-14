#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDDevice.h>
#include <IOKit/hid/IOHIDKeys.h>

int main(int argc, char **argv) {
    int target_mode = 7; // Constant mode = 7 (so mode-1 = 6)
    int target_color = 0; // Red = 0
    int target_bright = 5; // Brightness = 5 (so bright-1 = 4)
    int target_speed = 3; // Speed = 3 (so speed-1 = 2)

    if (argc > 1) target_mode = atoi(argv[1]);
    if (argc > 2) target_color = atoi(argv[2]);

    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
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
    printf("IOHIDManagerOpen: 0x%x\n", ret);

    CFSetRef devSet = IOHIDManagerCopyDevices(manager);
    if (!devSet || CFSetGetCount(devSet) == 0) {
        printf("Keyboard not found!\n");
        return 1;
    }

    CFIndex count = CFSetGetCount(devSet);
    const void *devices[count];
    CFSetGetValues(devSet, devices);
    IOHIDDeviceRef dev = (IOHIDDeviceRef)devices[0];

    // Build the 64-byte packet
    uint8_t pkt[64] = {0};
    pkt[0] = 0xAA; // 170
    pkt[1] = 0x55; // 85
    pkt[2] = 0xCC; // 204
    pkt[3] = 0x33; // 51
    pkt[4] = 7;    // CMD_LIGHT_MODE
    pkt[5] = (uint8_t)(target_mode - 1);       // mode - 1
    pkt[6] = (uint8_t)(target_bright - 1);     // brightness - 1
    pkt[7] = (uint8_t)(target_speed - 1);      // speed - 1
    pkt[8] = 0;                                // direction
    pkt[9] = (uint8_t)target_color;            // colorindex

    printf("Sending packet for Mode %d, Color %d, Brightness %d, Speed %d:\n",
           target_mode, target_color, target_bright, target_speed);
    printf("Bytes: ");
    for (int i = 0; i < 16; i++) printf("%02X ", pkt[i]);
    printf("\n");

    IOReturn r = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, pkt, 64);
    printf("Result: 0x%x (%s)\n", r, r == kIOReturnSuccess ? "SUCCESS" : "FAILED");

    return 0;
}
