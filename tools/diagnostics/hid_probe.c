#include <stdio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

int main() {
    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    IOHIDManagerSetDeviceMatching(manager, NULL);
    IOHIDManagerOpen(manager, kIOHIDOptionsTypeNone);

    CFSetRef deviceSet = IOHIDManagerCopyDevices(manager);
    if (!deviceSet) {
        printf("No devices found.\n");
        return 0;
    }

    CFIndex count = CFSetGetCount(deviceSet);
    IOHIDDeviceRef devices[count];
    CFSetGetValues(deviceSet, (const void **)devices);

    printf("Total HID Devices: %ld\n", count);
    for (CFIndex i = 0; i < count; i++) {
        IOHIDDeviceRef dev = devices[i];
        
        CFStringRef prod = (CFStringRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDProductKey));
        CFNumberRef vidNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDVendorIDKey));
        CFNumberRef pidNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDProductIDKey));
        CFNumberRef upNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsagePageKey));
        CFNumberRef uNum = (CFNumberRef)IOHIDDeviceGetProperty(dev, CFSTR(kIOHIDPrimaryUsageKey));

        int vid = 0, pid = 0, up = 0, u = 0;
        if (vidNum) CFNumberGetValue(vidNum, kCFNumberIntType, &vid);
        if (pidNum) CFNumberGetValue(pidNum, kCFNumberIntType, &pid);
        if (upNum) CFNumberGetValue(upNum, kCFNumberIntType, &up);
        if (uNum) CFNumberGetValue(uNum, kCFNumberIntType, &u);

        char prodStr[256] = "Unknown";
        if (prod) CFStringGetCString(prod, prodStr, sizeof(prodStr), kCFStringEncodingUTF8);

        if (vid == 0x320F || vid == 0x36B0 || strstr(prodStr, "Wireless") || strstr(prodStr, "Ronin") || vid == 12815) {
            printf("MATCH -> Product: %s | VID: 0x%04X (%d) | PID: 0x%04X (%d) | UsagePage: 0x%04X | Usage: 0x%04X\n",
                   prodStr, vid, vid, pid, pid, up, u);
        }
    }

    CFRelease(deviceSet);
    CFRelease(manager);
    return 0;
}
