#include <stdio.h>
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

        if (vid == 0x1A2C && pid == 0x8FF0) {
            printf("\n--- Dev [%ld] UP: 0x%04X, U: 0x%04X ---\n", i, up, u);
            CFNumberRef maxIn = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDMaxInputReportSizeKey));
            CFNumberRef maxOut = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDMaxOutputReportSizeKey));
            CFNumberRef maxFeat = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDMaxFeatureReportSizeKey));
            int inSz = 0, outSz = 0, featSz = 0;
            if (maxIn) CFNumberGetValue(maxIn, kCFNumberIntType, &inSz);
            if (maxOut) CFNumberGetValue(maxOut, kCFNumberIntType, &outSz);
            if (maxFeat) CFNumberGetValue(maxFeat, kCFNumberIntType, &featSz);
            printf("MaxInput: %d, MaxOutput: %d, MaxFeature: %d\n", inSz, outSz, featSz);

            CFDataRef desc = (CFDataRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDReportDescriptorKey));
            if (desc) {
                CFIndex len = CFDataGetLength(desc);
                const UInt8 *bytes = CFDataGetBytePtr(desc);
                printf("Desc len %ld: ", len);
                for (int j = 0; j < len && j < 24; j++) printf("%02X ", bytes[j]);
                printf("\n");
            }
        }
    }
    return 0;
}
