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
    if (!devSet || CFSetGetCount(devSet) == 0) {
        printf("Keyboard not found\n");
        return 1;
    }
    CFIndex count = CFSetGetCount(devSet);
    const void *devices[count];
    CFSetGetValues(devSet, devices);
    IOHIDDeviceRef dev = (IOHIDDeviceRef)devices[0];

    // Buffer 600 bytes
    uint8_t rgb[600] = {0};
    // Default all keys to cyan (0, 200, 255)
    for (int i = 0; i < 110; i++) {
        rgb[i*3 + 0] = 0;
        rgb[i*3 + 1] = 180;
        rgb[i*3 + 2] = 255;
    }
    // Set WASD to bright red (255, 0, 0)
    // W=55, A=59, S=60, D=61
    int wasd[] = {55, 59, 60, 61, 15, 94}; // W, A, S, D, ESC, SPACE
    for (int i = 0; i < 6; i++) {
        int idx = wasd[i];
        rgb[idx*3 + 0] = 255;
        rgb[idx*3 + 1] = 0;
        rgb[idx*3 + 2] = 0;
    }

    printf("Sending Custom Lighting packets...\n");

    for (int pass = 0; pass < 2; pass++) {
        uint8_t initPkt[64] = {0};
        initPkt[0] = 0xAA; initPkt[1] = 0x55; initPkt[2] = 0xCC; initPkt[3] = 0x33; initPkt[4] = 11;
        IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, initPkt, 64);
        usleep(10000);

        int offset = 0;
        for (int chunk = 0; chunk < 6; chunk++) {
            uint8_t pkt[64] = {0};
            pkt[0] = 0xAA;
            pkt[1] = 0x55;
            pkt[2] = 0xCC;
            pkt[3] = 0x33;
            pkt[4] = (uint8_t)(246 + chunk);
            for (int i = 0; i < 54 && (offset + i) < 600; i++) {
                pkt[5 + i] = rgb[offset + i];
            }
            offset += 54;
            IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, pkt, 64);
            usleep(2000);
        }
        if (pass == 0) usleep(100000);
    }

    // Commit packet: AA 55 CC 33 0A
    uint8_t commitPkt[64] = {0};
    commitPkt[0] = 0xAA; commitPkt[1] = 0x55; commitPkt[2] = 0xCC; commitPkt[3] = 0x33; commitPkt[4] = 10;
    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, commitPkt, 64);
    usleep(10000);

    // Switch mode to 23
    uint8_t modePkt[64] = {0};
    modePkt[0] = 0xAA; modePkt[1] = 0x55; modePkt[2] = 0xCC; modePkt[3] = 0x33;
    modePkt[4] = 7;
    modePkt[5] = 22; // 23 - 1
    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, modePkt, 64);
    usleep(50000);

    // AA 55 CC 33 0B
    uint8_t actPkt[64] = {0};
    actPkt[0] = 0xAA; actPkt[1] = 0x55; actPkt[2] = 0xCC; actPkt[3] = 0x33; actPkt[4] = 11;
    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, actPkt, 64);

    printf("Done! Custom per-key lighting sent!\n");
    return 0;
}
