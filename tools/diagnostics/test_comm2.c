#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

static void inputCallback(void *context, IOReturn result, void *sender, IOHIDReportType type,
                          uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    printf(">>> RECEIVED INPUT REPORT (ID: %u, len: %ld):\n    ", reportID, reportLength);
    for (int i = 0; i < reportLength; i++) {
        printf("%02X ", report[i]);
        if ((i + 1) % 16 == 0) printf("\n    ");
    }
    printf("\n");
}

int main() {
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
        IOHIDDeviceRef dev = devices[i];
        CFNumberRef vidNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDVendorIDKey));
        CFNumberRef pidNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDProductIDKey));
        CFNumberRef upNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsagePageKey));

        int vid = 0, pid = 0, up = 0;
        if (vidNum) CFNumberGetValue(vidNum, kCFNumberIntType, &vid);
        if (pidNum) CFNumberGetValue(pidNum, kCFNumberIntType, &pid);
        if (upNum) CFNumberGetValue(upNum, kCFNumberIntType, &up);

        if (vid == 0x1A2C && pid == 0x8FF0 && (up & 0xFF00) == 0xFF00) {
            targetDev = dev;
            break;
        }
    }

    if (!targetDev) {
        printf("Target dev not found\n");
        return 1;
    }

    IOReturn ret = IOHIDDeviceOpen(targetDev, kIOHIDOptionsTypeNone);
    printf("Device opened: 0x%x\n", ret);

    static uint8_t inBuf[64];
    IOHIDDeviceRegisterInputReportCallback(targetDev, inBuf, 64, inputCallback, NULL);
    IOHIDDeviceScheduleWithRunLoop(targetDev, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);

    // First send startComm: [0, 1, 0] -> report payload: [0, 1, 0, ...]
    uint8_t startComm[64] = {0};
    startComm[0] = 0;
    startComm[1] = 1;
    startComm[2] = 0;
    ret = IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, startComm, 64);
    printf("startComm SetReport ID 0 ret: 0x%x\n", ret);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.2, false);

    // Send getDeviceBaseInfo: [0, 0, 3, 34]
    uint8_t getBase[64] = {0};
    getBase[0] = 0;
    getBase[1] = 0;
    getBase[2] = 3;
    getBase[3] = 34;
    ret = IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, getBase, 64);
    printf("getDeviceBaseInfo SetReport ret: 0x%x\n", ret);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false);

    // Send getFuncInfo: [0, 0, 5, 34]
    uint8_t getFunc[64] = {0};
    getFunc[0] = 0;
    getFunc[1] = 0;
    getFunc[2] = 5;
    getFunc[3] = 34;
    ret = IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, getFunc, 64);
    printf("getFuncInfo SetReport ret: 0x%x\n", ret);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false);

    IOHIDDeviceClose(targetDev, kIOHIDOptionsTypeNone);
    return 0;
}
