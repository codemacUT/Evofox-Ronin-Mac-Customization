#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDDevice.h>
#include <IOKit/hid/IOHIDKeys.h>

static uint8_t lastReport[64];
static int gotReport = 0;

void inCb(void *context, IOReturn result, void *sender, IOHIDReportType type, uint32_t reportID, uint8_t *report, CFIndex reportLength) {
    if (reportLength >= 18 && report[0] == 0xAA && report[4] == 0x0E) {
        memcpy(lastReport, report, 64);
        gotReport = 1;
    }
}

int main(int argc, char **argv) {
    IOHIDManagerRef mgr = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    IOHIDManagerSetDeviceMatching(mgr, NULL);
    IOHIDManagerRegisterInputReportCallback(mgr, inCb, NULL);
    IOHIDManagerScheduleWithRunLoop(mgr, CFRunLoopGetCurrent(), kCFRunLoopCommonModes);
    IOHIDManagerOpen(mgr, kIOHIDOptionsTypeNone);

    CFSetRef devSet = IOHIDManagerCopyDevices(mgr);
    if (!devSet) return 1;
    CFIndex count = CFSetGetCount(devSet);
    const void *devices[count];
    CFSetGetValues(devSet, devices);

    IOHIDDeviceRef dev = NULL;
    for (CFIndex i = 0; i < count; i++) {
        int vid = 0, pid = 0, up = 0, u = 0;
        CFNumberRef nVid = (CFNumberRef)IOHIDDeviceGetProperty((IOHIDDeviceRef)devices[i], CFSTR(kIOHIDVendorIDKey));
        CFNumberRef nPid = (CFNumberRef)IOHIDDeviceGetProperty((IOHIDDeviceRef)devices[i], CFSTR(kIOHIDProductIDKey));
        CFNumberRef nUp = (CFNumberRef)IOHIDDeviceGetProperty((IOHIDDeviceRef)devices[i], CFSTR(kIOHIDPrimaryUsagePageKey));
        CFNumberRef nU = (CFNumberRef)IOHIDDeviceGetProperty((IOHIDDeviceRef)devices[i], CFSTR(kIOHIDPrimaryUsageKey));
        if (nVid) CFNumberGetValue(nVid, kCFNumberIntType, &vid);
        if (nPid) CFNumberGetValue(nPid, kCFNumberIntType, &pid);
        if (nUp) CFNumberGetValue(nUp, kCFNumberIntType, &up);
        if (nU) CFNumberGetValue(nU, kCFNumberIntType, &u);
        if (vid == 0x1A2C && (pid == 0x8FF0 || pid == 0xA157) && (up == 0xFF02 || (up & 0xFF00) == 0xFF00)) {
            dev = (IOHIDDeviceRef)devices[i];
            break;
        }
    }

    if (!dev) {
        printf("Dev not found\n");
        return 1;
    }

    int modeToSet = 0; // 0 = Flow (id 1)
    if (argc > 1) modeToSet = atoi(argv[1]);

    printf("Setting mode %d (effectId %d)...\n", modeToSet, modeToSet + 1);
    uint8_t setPkt[64] = {0xAA, 0x55, 0xCC, 0x33, 0x07, (uint8_t)modeToSet, 4, 2, 0, 7};
    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, setPkt, 64);
    usleep(50000);

    // Query back
    uint8_t qPkt[64] = {0xAA, 0x55, 0xCC, 0x33, 0x0E};
    gotReport = 0;
    IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, qPkt, 64);
    for (int t = 0; t < 20 && !gotReport; t++) {
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false);
    }
    printf("Result report: byte14=0x%02X (%d), byte15=0x%02X (%d), byte16=0x%02X (%d), byte17=0x%02X (%d)\n",
           lastReport[14], lastReport[14], lastReport[15], lastReport[15], lastReport[16], lastReport[16], lastReport[17], lastReport[17]);

    return 0;
}
