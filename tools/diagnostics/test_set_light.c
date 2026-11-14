#include <stdio.h>
#include <string.h>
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
        printf("Device not found.\n");
        return 1;
    }

    // 1. startComm
    uint8_t startPkt[64] = {0};
    startPkt[0] = 1;
    startPkt[1] = 0;
    startPkt[2] = 1;
    startPkt[3] = 0;
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, startPkt, 64);
    usleep(50000); // 50ms

    // 2. setFuncInfo
    // Mode 4 = Spectrum (Rainbow cycle), Brightness = 3, Speed = 3
    uint8_t setPkt[64] = {0};
    setPkt[0] = 0;
    setPkt[1] = 0;
    setPkt[2] = 0;
    setPkt[3] = 6;  // Command 6: setFuncInfo
    setPkt[4] = 56; // Length
    setPkt[5] = 0;
    setPkt[6] = 0;
    setPkt[7] = 0;

    // t array starts at setPkt[8]
    // t[1] is lightMode -> setPkt[8 + 1]
    int mode = 4; // Spectrum
    int brightness = 3;
    int speed = 3;
    if (argc > 1) mode = atoi(argv[1]);
    if (argc > 2) brightness = atoi(argv[2]);

    setPkt[8 + 1] = (uint8_t)mode;
    setPkt[8 + 2] = (uint8_t)brightness;
    setPkt[8 + 3] = (uint8_t)speed;
    setPkt[8 + 6] = 255; // R
    setPkt[8 + 7] = 0;   // G
    setPkt[8 + 8] = 0;   // B

    printf("Sending setFuncInfo (Mode: %d, Brightness: %d)...\n", mode, brightness);
    IOReturn ret = IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, setPkt, 64);
    printf("SetReport result: 0x%x\n", ret);
    usleep(50000);

    // 3. stopComm
    uint8_t stopPkt[64] = {0};
    stopPkt[0] = 2;
    stopPkt[1] = 0;
    stopPkt[2] = 2;
    stopPkt[3] = 0;
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, stopPkt, 64);
    usleep(50000);

    printf("Done!\n");
    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    return 0;
}
