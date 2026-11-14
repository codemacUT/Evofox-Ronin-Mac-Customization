#include <stdio.h>
#include <string.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

static void inputCallback(void *context, IOReturn result, void *sender, IOHIDReportType type,
                          uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    if (reportLength == 64) {
        printf("\n>>> RECEIVED 64-BYTE REPORT:\n    ");
        for (int i = 0; i < reportLength; i++) {
            printf("%02X ", report[i]);
            if ((i + 1) % 16 == 0 && i + 1 < reportLength) printf("\n    ");
        }
        printf("\n");

        if (report[0] == 0 && report[2] == 5) {
            printf("--- PARSED FUNC INFO (getFuncInfo response) ---\n");
            uint8_t *f = &report[7];
            printf("Light Mode: %u\n", f[1]);
            printf("Brightness: %u\n", f[2]);
            printf("Speed: %u\n", f[3]);
            printf("Direction: %u\n", f[4]);
            printf("MixColor: %u\n", f[5]);
            printf("Light RGB: (%u, %u, %u)\n", f[6], f[7], f[8]);
            printf("Custom Base RGB: (%u, %u, %u)\n", f[10], f[11], f[12]);
            printf("Report Rate: %u\n", f[22]);
            printf("Hit Rate: %u\n", f[23]);
            printf("Hit Delay: %u\n", f[24]);
        }
        fflush(stdout);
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

    printf("Step 1: startComm [01 00 01 00...]\n");
    uint8_t pkt[64] = {0};
    pkt[0] = 1;
    pkt[1] = 0;
    pkt[2] = 1;
    pkt[3] = 0;
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, pkt, 64);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.2, false);

    printf("Step 2: getFuncInfo [00 00 05 22...]\n");
    memset(pkt, 0, sizeof(pkt));
    pkt[0] = 0;
    pkt[1] = 0;
    pkt[2] = 5;
    pkt[3] = 34; // 0x22
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, pkt, 64);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false);

    printf("Step 3: stopComm [02 00 02 00...]\n");
    memset(pkt, 0, sizeof(pkt));
    pkt[0] = 2;
    pkt[1] = 0;
    pkt[2] = 2;
    pkt[3] = 0;
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, pkt, 64);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.2, false);

    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    return 0;
}
