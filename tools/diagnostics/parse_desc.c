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

        int vid = 0, pid = 0, up = 0;
        if (vidNum) CFNumberGetValue(vidNum, kCFNumberIntType, &vid);
        if (pidNum) CFNumberGetValue(pidNum, kCFNumberIntType, &pid);
        if (upNum) CFNumberGetValue(upNum, kCFNumberIntType, &up);

        if (vid == 0x1A2C && pid == 0x8FF0 && (up & 0xFF00) == 0xFF00) {
            CFDataRef desc = (CFDataRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDReportDescriptorKey));
            if (desc) {
                CFIndex len = CFDataGetLength(desc);
                const UInt8 *bytes = CFDataGetBytePtr(desc);
                printf("Report Descriptor (%ld bytes):\n", len);
                for (CFIndex j = 0; j < len; j++) {
                    printf("%02X ", bytes[j]);
                    if ((j + 1) % 16 == 0) printf("\n");
                }
                printf("\n");
            }
            
            CFNumberRef maxIn = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDMaxInputReportSizeKey));
            CFNumberRef maxOut = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDMaxOutputReportSizeKey));
            CFNumberRef maxFeat = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDMaxFeatureReportSizeKey));
            int inSz = 0, outSz = 0, featSz = 0;
            if (maxIn) CFNumberGetValue(maxIn, kCFNumberIntType, &inSz);
            if (maxOut) CFNumberGetValue(maxOut, kCFNumberIntType, &outSz);
            if (maxFeat) CFNumberGetValue(maxFeat, kCFNumberIntType, &featSz);
            printf("MaxInput: %d, MaxOutput: %d, MaxFeature: %d\n", inSz, outSz, featSz);
        }
    }
    return 0;
}
