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

    IOHIDDeviceRef targetDev = NULL;
    for (CFIndex i = 0; i < count; i++) {
        int vid = 0, pid = 0, up = 0;
        CFNumberRef v = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDVendorIDKey));
        CFNumberRef p = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDProductIDKey));
        CFNumberRef u = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDPrimaryUsagePageKey));
        if (v) CFNumberGetValue(v, kCFNumberIntType, &vid);
        if (p) CFNumberGetValue(p, kCFNumberIntType, &pid);
        if (u) CFNumberGetValue(u, kCFNumberIntType, &up);

        if (vid == 0x1A2C && pid == 0x8FF0 && (up & 0xFF00) == 0xFF00) {
            targetDev = devices[i];
            break;
        }
    }

    if (!targetDev) {
        printf("Device not found\n");
        return 1;
    }

    int mode = 4; // Spectrum
    int brightness = 3;
    int speed = 3;
    if (argc > 1) mode = atoi(argv[1]);
    if (argc > 2) brightness = atoi(argv[2]);

    printf("Testing Mode %d, Brightness %d...\n", mode, brightness);

    // 1. startComm: [1, 0, 1, 0, ...]
    uint8_t startPkt[64] = {0};
    startPkt[0] = 1;
    startPkt[2] = 1;
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, startPkt, 64);
    usleep(30000);

    // 2. setFuncInfo:
    // Byte 0: 0
    // Byte 1: 0
    // Byte 2: 6 (Command 6)
    // Byte 3: 56 (Length)
    // Byte 4: 0
    // Byte 5: 0
    // Byte 6: 0
    // Byte 7: t[0]
    // Byte 8: t[1] (mode)
    // Byte 9: t[2] (brightness)
    // Byte 10: t[3] (speed)
    uint8_t setPkt[64] = {0};
    setPkt[0] = 0;
    setPkt[1] = 0;
    setPkt[2] = 6;
    setPkt[3] = 56;
    setPkt[4] = 0;
    setPkt[5] = 0;
    setPkt[6] = 0;

    setPkt[7 + 1] = (uint8_t)mode;
    setPkt[7 + 2] = (uint8_t)brightness;
    setPkt[7 + 3] = (uint8_t)speed;
    setPkt[7 + 6] = 255; // R
    setPkt[7 + 7] = 0;   // G
    setPkt[7 + 8] = 0;   // B
    setPkt[7 + 32] = 255;
    setPkt[7 + 33] = 0;
    setPkt[7 + 34] = 0;

    IOReturn r = IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, setPkt, 64);
    printf("setFuncInfo result: 0x%x\n", r);
    usleep(30000);

    // 3. stopComm: [2, 0, 2, 0, ...]
    uint8_t stopPkt[64] = {0};
    stopPkt[0] = 2;
    stopPkt[2] = 2;
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, stopPkt, 64);
    usleep(30000);

    printf("Done!\n");
    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    return 0;
}
