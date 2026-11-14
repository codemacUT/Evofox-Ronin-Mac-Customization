#include <stdio.h>
#include <string.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

int main() {
    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    IOHIDManagerSetDeviceMatching(manager, NULL);
    IOHIDManagerOpen(manager, kIOHIDOptionsTypeNone);

    CFSetRef deviceSet = IOHIDManagerCopyDevices(manager);
    if (!deviceSet) return 1;

    CFIndex count = CFSetGetCount(deviceSet);
    IOHIDDeviceRef devices[count];
    CFSetGetValues(deviceSet, (const void **)devices);

    IOHIDDeviceRef dev = NULL;
    for (CFIndex i = 0; i < count; i++) {
        int vid = 0, pid = 0, up = 0;
        CFNumberRef v = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDVendorIDKey));
        CFNumberRef p = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDProductIDKey));
        CFNumberRef u = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDPrimaryUsagePageKey));
        if (v) CFNumberGetValue(v, kCFNumberIntType, &vid);
        if (p) CFNumberGetValue(p, kCFNumberIntType, &pid);
        if (u) CFNumberGetValue(u, kCFNumberIntType, &up);

        if (vid == 0x1A2C && pid == 0x8FF0 && (up & 0xFF00) == 0xFF00) {
            dev = devices[i];
            break;
        }
    }

    if (!dev) return 1;
    IOHIDDeviceOpen(dev, kIOHIDOptionsTypeNone);

    uint8_t out[64] = {0};
    out[0] = 0;
    out[1] = 0;
    out[2] = 3;
    out[3] = 34;
    IOReturn r = IOHIDDeviceSetReport(dev, kIOHIDReportTypeOutput, 0, out, 64);
    printf("SetReport: 0x%x\n", r);

    // Try IOHIDDeviceGetReport for Input report
    uint8_t inBuf[64] = {0};
    CFIndex inLen = 64;
    r = IOHIDDeviceGetReport(dev, kIOHIDReportTypeInput, 0, inBuf, &inLen);
    printf("GetReport Input: 0x%x, len: %ld\n", r, inLen);
    if (r == 0) {
        printf("Data: ");
        for (int i = 0; i < inLen; i++) printf("%02X ", inBuf[i]);
        printf("\n");
    }

    // Try IOHIDDeviceGetReport for Feature report
    inLen = 64;
    r = IOHIDDeviceGetReport(dev, kIOHIDReportTypeFeature, 0, inBuf, &inLen);
    printf("GetReport Feature: 0x%x, len: %ld\n", r, inLen);

    IOHIDDeviceClose(dev, kIOHIDOptionsTypeNone);
    return 0;
}
