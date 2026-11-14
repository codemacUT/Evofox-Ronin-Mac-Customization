#include <stdio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

int main() {
    IOHIDManagerRef mgr = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    IOHIDManagerSetDeviceMatching(mgr, NULL);
    IOHIDManagerOpen(mgr, kIOHIDOptionsTypeNone);

    CFSetRef devSet = IOHIDManagerCopyDevices(mgr);
    if (!devSet) return 1;
    CFIndex count = CFSetGetCount(devSet);
    const void *devices[count];
    CFSetGetValues(devSet, devices);

    for (CFIndex i = 0; i < count; i++) {
        IOHIDDeviceRef dev = (IOHIDDeviceRef)devices[i];
        int vid = 0, pid = 0;
        CFNumberRef nVid = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDVendorIDKey));
        CFNumberRef nPid = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDProductIDKey));
        if (nVid) CFNumberGetValue(nVid, kCFNumberIntType, &vid);
        if (nPid) CFNumberGetValue(nPid, kCFNumberIntType, &pid);

        if (vid == 0x1A2C && pid == 0x8FF0) {
            int primUp = 0, primU = 0, devUp = 0, devU = 0;
            CFNumberRef nPrimUp = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsagePageKey));
            CFNumberRef nPrimU = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsageKey));
            CFNumberRef nDevUp = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDDeviceUsagePageKey));
            CFNumberRef nDevU = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDDeviceUsageKey));
            if (nPrimUp) CFNumberGetValue(nPrimUp, kCFNumberIntType, &primUp);
            if (nPrimU) CFNumberGetValue(nPrimU, kCFNumberIntType, &primU);
            if (nDevUp) CFNumberGetValue(nDevUp, kCFNumberIntType, &devUp);
            if (nDevU) CFNumberGetValue(nDevU, kCFNumberIntType, &devU);
            printf("Dev: PrimUP=0x%04X PrimU=0x%04X | DevUP=0x%04X DevU=0x%04X\n", primUp, primU, devUp, devU);
        }
    }
    return 0;
}
