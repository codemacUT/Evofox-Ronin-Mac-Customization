#include <stdio.h>
#include <unistd.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

static int reportCount = 0;
void inCallback(void *context, IOReturn result, void *sender, IOHIDReportType type, uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    if (reportLength >= 18 && report[0] == 0xAA && report[4] == 0x0E) {
        reportCount++;
        printf("[%d] Got status report! batt=%d\n", reportCount, report[5]);
    }
}

int main() {
    IOHIDManagerRef mgr = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    IOHIDManagerSetDeviceMatching(mgr, NULL);
    IOHIDManagerRegisterInputReportCallback(mgr, inCallback, NULL);
    IOHIDManagerScheduleWithRunLoop(mgr, CFRunLoopGetCurrent(), kCFRunLoopCommonModes);
    IOHIDManagerOpen(mgr, kIOHIDOptionsTypeNone);

    CFSetRef devSet = IOHIDManagerCopyDevices(mgr);
    CFIndex count = CFSetGetCount(devSet);
    const void *devices[count];
    CFSetGetValues(devSet, devices);

    IOHIDDeviceRef dev = NULL;
    for (CFIndex i = 0; i < count; i++) {
        int vid = 0, pid = 0, up = 0, u = 0;
        CFNumberRef nVid = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDVendorIDKey));
        CFNumberRef nPid = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDProductIDKey));
        CFNumberRef nUp = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDPrimaryUsagePageKey));
        CFNumberRef nU = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDPrimaryUsageKey));
        if (nVid) CFNumberGetValue(nVid, kCFNumberIntType, &vid);
        if (nPid) CFNumberGetValue(nPid, kCFNumberIntType, &pid);
        if (nUp) CFNumberGetValue(nUp, kCFNumberIntType, &up);
        if (nU) CFNumberGetValue(nU, kCFNumberIntType, &u);
        if (vid == 0x1A2C && pid == 0x8FF0 && up == 0xFF02 && u == 0x0002) {
            dev = (IOHIDDeviceRef)devices[i];
            break;
        }
    }

    if (!dev) {
        printf("Dev not found\n");
        return 1;
    }

    uint8_t pkt[64] = {0xAA, 0x55, 0xCC, 0x33, 0x0E};
    for (int iter = 1; iter <= 5; iter++) {
        printf("Querying iteration %d...\n", iter);
        IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, pkt, 64);
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 2.0, false);
    }

    return 0;
}
