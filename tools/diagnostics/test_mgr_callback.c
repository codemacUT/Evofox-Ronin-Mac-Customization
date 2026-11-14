#include <stdio.h>
#include <string.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

static void inputCallback(void *context, IOReturn result, void *sender, IOHIDReportType type,
                          uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    printf(">>> INPUT REPORT RECEIVED (ID: %u, len: %ld):\n    ", reportID, reportLength);
    for (int i = 0; i < reportLength; i++) {
        printf("%02X ", report[i]);
    }
    printf("\n");
    fflush(stdout);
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
        printf("Sending startComm and getFuncInfo...\n");
        uint8_t startComm[64] = {0};
        startComm[1] = 1;
        IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, startComm, 64);

        uint8_t getFunc[64] = {0};
        getFunc[2] = 5;
        getFunc[3] = 34;
        IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, getFunc, 64);
    }

    printf("Waiting for 2 seconds...\n");
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 2.0, false);

    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    return 0;
}
