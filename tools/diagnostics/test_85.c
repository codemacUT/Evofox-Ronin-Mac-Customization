#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>

int main(int argc, char **argv) {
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
        int vid = 0, pid = 0, up = 0;
        CFNumberRef v = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDVendorIDKey));
        CFNumberRef p = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDProductIDKey));
        CFNumberRef u = (CFNumberRef)IOHIDDeviceGetProperty(devices[i], CFSTR(kIOHIDPrimaryUsagePageKey));
        if (v) CFNumberGetValue(v, kCFNumberIntType, &vid);
        if (p) CFNumberGetValue(p, kCFNumberIntType, &pid);
        if (u) CFNumberGetValue(u, kCFNumberIntType, &up);

        if (vid == 0x1A2C && pid == 0x8FF0 && (up & 0xFF00) == 0xFF00) {
            targetDev = devices[i];
            break;
        }
    }

    if (!targetDev) {
        printf("Device not found\n");
        return 1;
    }

    int mode = 4; // Spectrum
    int brightness = 3;
    int speed = 3;
    if (argc > 1) mode = atoi(argv[1]);

    printf("Sending Report 85 (0x55) for mode %d...\n", mode);

    // o has 64 bytes
    // o[8] = effect, o[9] = brightness, o[10] = speed, o[12] = 0, o[14] = R, o[15] = G, o[16] = B
    uint8_t data[56] = {0};
    data[8] = (uint8_t)mode;
    data[9] = (uint8_t)brightness;
    data[10] = (uint8_t)speed;
    data[12] = 0;
    data[14] = 255; // Red
    data[15] = 0;
    data[16] = 0;

    // r = [a, c, d, 0, ...s]
    // a = 56, c = 0, d = 0, 0
    uint8_t r[60] = {0};
    r[0] = 56;
    r[1] = 0;
    r[2] = 0;
    r[3] = 0;
    memcpy(&r[4], data, 56);

    uint32_t sum = 0;
    for (int i = 0; i < 60; i++) sum += r[i];
    uint8_t checksum = (uint8_t)(sum & 0xFF);

    // sendDeviceData(85, [e, 0, u, ...r])
    // byte 0: 85 (0x55)
    // byte 1: e = 6
    // byte 2: 0
    // byte 3: checksum
    // byte 4..63: r[0..59]
    uint8_t pkt[64] = {0};
    pkt[0] = 85;
    pkt[1] = 6;
    pkt[2] = 0;
    pkt[3] = checksum;
    memcpy(&pkt[4], r, 60);

    IOReturn ret = IOHIDDeviceSetReport(targetDev, kIOHIDReportTypeOutput, 0, pkt, 64);
    printf("SetReport 85 returned: 0x%x\n", ret);

    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    return 0;
}
