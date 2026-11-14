#include <stdio.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDDevice.h>
#include <IOKit/hid/IOHIDKeys.h>

int main() {
    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    CFMutableDictionaryRef match = CFDictionaryCreateMutable(kCFAllocatorDefault, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    int vid = 0x1A2C;
    int pid = 0x8FF0;
    CFNumberRef nVid = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &vid);
    CFNumberRef nPid = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &pid);
    CFDictionarySetValue(match, CFSTR(kIOHIDVendorIDKey), nVid);
    CFDictionarySetValue(match, CFSTR(kIOHIDProductIDKey), nPid);
    IOHIDManagerSetDeviceMatching(manager, match);
    IOHIDManagerOpen(manager, kIOHIDOptionsTypeNone);

    CFSetRef devSet = IOHIDManagerCopyDevices(manager);
    if (!devSet) return 1;
    CFIndex count = CFSetGetCount(devSet);
    const void *devices[count];
    CFSetGetValues(devSet, devices);

    for (int i = 0; i < count; i++) {
        IOHIDDeviceRef dev = (IOHIDDeviceRef)devices[i];
        int up = 0, u = 0, maxOut = 0, maxIn = 0;
        CFTypeRef tUp = IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsagePageKey));
        CFTypeRef tU = IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsageKey));
        CFTypeRef tOut = IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDMaxOutputReportSizeKey));
        CFTypeRef tIn = IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDMaxInputReportSizeKey));
        if (tUp) CFNumberGetValue((CFNumberRef)tUp, kCFNumberIntType, &up);
        if (tU) CFNumberGetValue((CFNumberRef)tU, kCFNumberIntType, &u);
        if (tOut) CFNumberGetValue((CFNumberRef)tOut, kCFNumberIntType, &maxOut);
        if (tIn) CFNumberGetValue((CFNumberRef)tIn, kCFNumberIntType, &maxIn);
        printf("Device %d: UsagePage=0x%04X Usage=0x%04X, MaxOut=%d, MaxIn=%d\n", i, up, u, maxOut, maxIn);

        // Inspect elements
        CFArrayRef elements = IOHIDDeviceCopyMatchingElements(dev, NULL, kIOHIDOptionsTypeNone);
        if (elements) {
            CFIndex elCount = CFArrayGetCount(elements);
            for (CFIndex e = 0; e < elCount; e++) {
                IOHIDElementRef el = (IOHIDElementRef)CFArrayGetValueAtIndex(elements, e);
                IOHIDElementType elType = IOHIDElementGetType(el);
                uint32_t rId = IOHIDElementGetReportID(el);
                uint32_t rSize = IOHIDElementGetReportSize(el);
                uint32_t rCount = IOHIDElementGetReportCount(el);
                uint32_t elUp = IOHIDElementGetUsagePage(el);
                uint32_t elU = IOHIDElementGetUsage(el);
                if (elType == kIOHIDElementTypeOutput || elType == kIOHIDElementTypeFeature) {
                    printf("  Element %ld: type=%d, reportId=%u, reportSize=%u, reportCount=%u, UP=0x%04X, U=0x%04X\n",
                           e, elType, rId, rSize, rCount, elUp, elU);
                }
            }
            CFRelease(elements);
        }
    }
    return 0;
}
