#include <stdio.h>
#include <string.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

static void inputCallback(void *context, IOReturn result, void *sender, IOHIDReportType type,
                          uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    if (reportLength == 64 && report[0] == 0xAA) {
        printf("\n>>> GOT KEYBOARD PACKET (cmd: 0x%02X, len: %ld):\n", report[1], reportLength);
        for (int i = 0; i < reportLength; i++) {
            printf("%02X ", report[i]);
            if ((i + 1) % 16 == 0) printf("\n");
        }
        printf("\n");
        if (report[1] == 0x14) { // CMD_GET_FUNCINFO
            uint8_t *t = &report[8];
            printf("--- PARSED FUNCTION INFO ---\n");
            printf("Profile: %u\n", t[0]);
            printf("Light Switch: %u\n", t[1]);
            printf("Light Mode: %u\n", t[2]);
            printf("Light Brightness: %u\n", t[3]);
            printf("Light Speed: %u\n", t[4]);
            printf("Light Mix Color: %u\n", t[5]);
            printf("Light Color Index: %u\n", t[6]);
            printf("Light RGB: (%u, %u, %u)\n", t[7], t[8], t[9]);
        }
    }
}

int main() {
    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    IOHIDManagerSetDeviceMatching(manager, NULL);
    IOHIDManagerRegisterInputReportCallback(manager, inputCallback, NULL);
    IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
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

    if (targetDev) {
        printf("Sending startComm (0x10)...\n");
        uint8_t startComm[64] = {0};
        startComm[0] = 0xAA;
        startComm[1] = 0x10;
        IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, startComm, 64);
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.1, false);

        printf("Sending CMD_GET_FUNCINFO (0x14)...\n");
        uint8_t getFunc[64] = {0};
        getFunc[0] = 0xAA;
        getFunc[1] = 0x14; // CMD_GET_FUNCINFO
        getFunc[2] = 0;
        getFunc[3] = 0;
        getFunc[4] = 56;
        IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, getFunc, 64);
    }

    printf("Waiting for response...\n");
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 1.0, false);

    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    return 0;
}
