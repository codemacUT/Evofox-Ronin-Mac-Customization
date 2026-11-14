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

    for (int i = 0; i < count; i++) {
        IOHIDDeviceRef dev = (IOHIDDeviceRef)devices[i];
        int vid = 0, pid = 0, up = 0, u = 0;
        CFNumberRef nVid = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDVendorIDKey));
        CFNumberRef nPid = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDProductIDKey));
        CFNumberRef nUp = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsagePageKey));
        CFNumberRef nU = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsageKey));
        if (nVid) CFNumberGetValue(nVid, kCFNumberIntType, &vid);
        if (nPid) CFNumberGetValue(nPid, kCFNumberIntType, &pid);
        if (nUp) CFNumberGetValue(nUp, kCFNumberIntType, &up);
        if (nU) CFNumberGetValue(nU, kCFNumberIntType, &u);

        if (vid == 0x1A2C && (pid == 0x8FF0 || pid == 0xA157)) {
            printf("Found Ronin Device: VID=0x%04X PID=0x%04X UsagePage=0x%04X Usage=0x%04X\n", vid, pid, up, u);
        }
    }
    return 0;
}
