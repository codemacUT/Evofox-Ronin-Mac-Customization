#include <stdio.h>
#include <string.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

static void inputCallback(void *context, IOReturn result, void *sender, IOHIDReportType type,
                          uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    if (reportLength == 64 && report[0] == 0xAA) {
        printf("\n>>> GOT RESPONSE (cmd: 0x%02X, marker: 0x%02X):\n", report[1], report[7]);
        for (int i = 0; i < reportLength; i++) {
            printf("%02X ", report[i]);
            if ((i + 1) % 16 == 0) printf("\n");
        }
        printf("\n");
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

    if (!targetDev) return 1;

    printf("Step 1: Sending startComm [AA 10]...\n");
    uint8_t pkt[64] = {0};
    pkt[0] = 0xAA;
    pkt[1] = 0x10;
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, pkt, 64);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.2, false);

    printf("Step 2: Sending CMD_GET_DEVICEINFO [AA 12 00 00 38]...\n");
    memset(pkt, 0, sizeof(pkt));
    pkt[0] = 0xAA;
    pkt[1] = 0x12; // 18 = CMD_GET_DEVICEINFO
    pkt[2] = 0x00;
    pkt[3] = 0x00;
    pkt[4] = 0x38; // 56
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, pkt, 64);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false);

    printf("Step 3: Sending CMD_GET_FUNCINFO [AA 14 00 00 38]...\n");
    memset(pkt, 0, sizeof(pkt));
    pkt[0] = 0xAA;
    pkt[1] = 0x14; // 20 = CMD_GET_FUNCINFO
    pkt[2] = 0x00;
    pkt[3] = 0x00;
    pkt[4] = 0x38; // 56
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, pkt, 64);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false);

    printf("Step 4: Sending stopComm [AA 11]...\n");
    memset(pkt, 0, sizeof(pkt));
    pkt[0] = 0xAA;
    pkt[1] = 0x11;
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, pkt, 64);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.2, false);

    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    return 0;
}
