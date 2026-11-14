#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

int main(int argc, char **argv) {
    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    IOHIDManagerSetDeviceMatching(manager, NULL);
    IOHIDManagerOpen(manager, kIOHIDOptionsTypeNone);

    CFSetRef deviceSet = IOHIDManagerCopyDevices(manager);
    if (!deviceSet) return 1;

    CFIndex count = CFSetGetCount(deviceSet);
    IOHIDDeviceRef devices[count];
    CFSetGetValues(deviceSet, (const void **)devices);

    IOHIDDeviceRef dev = NULL;
    for (CFIndex i = 0; i < count; i++) {
        int vid = 0, pid = 0, up = 0;
        CFNumberRef v = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDVendorIDKey));
        CFNumberRef p = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDProductIDKey));
        CFNumberRef u = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDPrimaryUsagePageKey));
        if (v) CFNumberGetValue(v, kCFNumberIntType, &vid);
        if (p) CFNumberGetValue(p, kCFNumberIntType, &pid);
        if (u) CFNumberGetValue(u, kCFNumberIntType, &up);

        if (vid == 0x1A2C && pid == 0x8FF0 && (up & 0xFF00) == 0xFF00) {
            dev = devices[i];
            break;
        }
    }

    if (!dev) return 1;

    int mode = 4; // Spectrum
    int brightness = 3;
    int speed = 3;
    int preset = 2; // Blue
    if (argc > 1) mode = atoi(argv[1]);
    if (argc > 2) brightness = atoi(argv[2]);

    printf("Sending real CMD_SET_FUNCINFO (0x15) on 0xAA:\n");
    printf("Mode: %d, Brightness: %d, Speed: %d\n", mode, brightness, speed);

    // 1. startComm: [0xAA, 0x10, 0, 0, 0, ...]
    uint8_t startPkt[64] = {0};
    startPkt[0] = 0xAA;
    startPkt[1] = 0x10;
    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, startPkt, 64);
    usleep(25000);

    // 2. setFuncInfo: [0xAA, 0x15, 0, 0, 56, 0, 0, 0, t[0]..t[55]]
    uint8_t pkt[64] = {0};
    pkt[0] = 0xAA;
    pkt[1] = 0x15; // 21 = CMD_SET_FUNCINFO
    pkt[2] = 0;
    pkt[3] = 0;
    pkt[4] = 56;
    pkt[5] = 0;
    pkt[6] = 0;
    pkt[7] = 0;

    // t array starts at pkt[8]
    pkt[8 + 0] = 0;           // profile 0
    pkt[8 + 1] = 1;           // lightSwitch (1 = ON)
    pkt[8 + 2] = (uint8_t)mode; // lightMode
    pkt[8 + 3] = (uint8_t)brightness; // brightness
    pkt[8 + 4] = (uint8_t)(6 - speed); // lightSpeed
    pkt[8 + 5] = 0;           // mixColor
    pkt[8 + 6] = (uint8_t)preset; // colorPreset
    pkt[8 + 7] = 0;           // R
    pkt[8 + 8] = 120;         // G
    pkt[8 + 9] = 255;         // B

    IOReturn ret = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, pkt, 64);
    printf("setFuncInfo returned: 0x%x\n", ret);
    usleep(25000);

    // 3. stopComm: [0xAA, 0x11, 0, 0, 0, ...]
    uint8_t stopPkt[64] = {0};
    stopPkt[0] = 0xAA;
    stopPkt[1] = 0x11;
    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, stopPkt, 64);
    usleep(25000);

    printf("Done!\n");
    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    return 0;
}
