#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

static void inputCallback(void *context, IOReturn result, void *sender, IOHIDReportType type,
                          uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    printf("Received Input Report (ID: %u, len: %ld): ", reportID, reportLength);
    for (int i = 0; i < reportLength && i < 32; i++) {
        printf("%02X ", report[i]);
    }
    printf("\n");
}

int main() {
    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    IOHIDManagerSetDeviceMatching(manager, NULL);
    IOHIDManagerOpen(manager, kIOHIDOptionsTypeNone);

    CFSetRef deviceSet = IOHIDManagerCopyDevices(manager);
    if (!deviceSet) {
        printf("No devices.\n");
        return 1;
    }

    CFIndex count = CFSetGetCount(deviceSet);
    IOHIDDeviceRef devices[count];
    CFSetGetValues(deviceSet, (const void **)devices);

    IOHIDDeviceRef targetDev = NULL;
    for (CFIndex i = 0; i < count; i++) {
        IOHIDDeviceRef dev = devices[i];
        CFNumberRef vidNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDVendorIDKey));
        CFNumberRef pidNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDProductIDKey));
        CFNumberRef upNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsagePageKey));
        CFNumberRef uNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsageKey));

        int vid = 0, pid = 0, up = 0, u = 0;
        if (vidNum) CFNumberGetValue(vidNum, kCFNumberIntType, &vid);
        if (pidNum) CFNumberGetValue(pidNum, kCFNumberIntType, &pid);
        if (upNum) CFNumberGetValue(upNum, kCFNumberIntType, &up);
        if (uNum) CFNumberGetValue(uNum, kCFNumberIntType, &u);

        // Check for vendor defined usage page (0xFF02, 0xFF1C, 0xFF60, etc.)
        if (vid == 0x1A2C && pid == 0x8FF0 && (up & 0xFF00) == 0xFF00) {
            printf("Found target device: VID 0x%04X PID 0x%04X UP 0x%04X U 0x%04X\n", vid, pid, up, u);
            targetDev = dev;
            break;
        }
    }

    if (!targetDev) {
        printf("Target device not found!\n");
        return 1;
    }

    IOReturn ret = IOHIDDeviceOpen(targetDev, kIOHIDOptionsTypeNone);
    printf("IOHIDDeviceOpen returned: 0x%x\n", ret);

    uint8_t inputBuffer[64];
    IOHIDDeviceRegisterInputReportCallback(targetDev, inputBuffer, sizeof(inputBuffer), inputCallback, NULL);
    IOHIDDeviceScheduleWithRunLoop(targetDev, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);

    // Test sending report ID 4 or 0
    uint8_t cmd[64] = {0};
    cmd[0] = 0; // or 4
    cmd[1] = 0;
    cmd[2] = 3;
    cmd[3] = 34;

    printf("Sending Output Report ID 4...\n");
    ret = IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 4, cmd, 64);
    printf("SetReport ID 4 returned: 0x%x\n", ret);

    if (ret != kIOReturnSuccess) {
        printf("Retrying with Report ID 0...\n");
        ret = IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, cmd, 64);
        printf("SetReport ID 0 returned: 0x%x\n", ret);
    }

    printf("Pumping runloop for 1 second...\n");
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 1.0, false);

    // Also try startComm: [0, 1, 0]
    uint8_t startComm[64] = {0};
    startComm[1] = 1;
    startComm[2] = 0;
    IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 4, startComm, 64);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false);

    IOHIDDeviceClose(targetDev, kIOHIDOptionsTypeNone);
    return 0;
}
