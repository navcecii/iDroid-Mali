// SPDX-License-Identifier: GPL-3.0-or-later
#import <Foundation/Foundation.h>
#import <IOSurface/IOSurface.h>

static void planes(unsigned count) {
  NSMutableArray *planes = [NSMutableArray array];
  for (unsigned i = 0; i < count; ++i) {
    [planes addObject:@{(id)kIOSurfacePlaneWidth:@64, (id)kIOSurfacePlaneHeight:@64,
                        (id)kIOSurfacePlaneBytesPerElement:@1, (id)kIOSurfacePlaneBytesPerRow:@64,
                        (id)kIOSurfacePlaneOffset:@(i * 16384), (id)kIOSurfacePlaneSize:@4096}];
  }
  NSDictionary *desc = @{(id)kIOSurfaceWidth:@64, (id)kIOSurfaceHeight:@64,
                          (id)kIOSurfaceAllocSize:@(count * 16384), (id)kIOSurfacePlaneInfo:planes};
  IOSurfaceRef s = IOSurfaceCreate((__bridge CFDictionaryRef)desc);
  printf("planes requested=%u created=%d returned=%zu\n", count, s != NULL, s ? IOSurfaceGetPlaneCount(s) : 0);
  if (s) CFRelease(s);
}
static void element(unsigned value) {
  NSDictionary *desc = @{(id)kIOSurfaceWidth:@1, (id)kIOSurfaceHeight:@1,
                          (id)kIOSurfaceBytesPerElement:@(value)};
  IOSurfaceRef s = IOSurfaceCreate((__bridge CFDictionaryRef)desc);
  printf("element requested=%u created=%d returned=%zu\n", value, s != NULL, s ? IOSurfaceGetBytesPerElement(s) : 0);
  if (s) CFRelease(s);
}
int main(void) { @autoreleasepool {
  for (unsigned n = 1; n <= 5; ++n) planes(n);
  element(4); element(65535); element(65536); element(65540);
  IOSurfaceRef s = IOSurfaceCreate((__bridge CFDictionaryRef)@{(id)kIOSurfaceWidth:@1, (id)kIOSurfaceHeight:@1});
  if (!s) return 1;
  CFDictionaryRef empty = IOSurfaceCopyAllValues(s);
  printf("attachments_initial_null=%d\n", empty == NULL);
  if (empty) CFRelease(empty);
  IOSurfaceSetValue(s, CFSTR("idroid-reference"), CFSTR("fixed-test-value"));
  CFDictionaryRef set = IOSurfaceCopyAllValues(s);
  printf("attachments_after_set_null=%d\n", set == NULL);
  if (set) CFRelease(set);
  IOSurfaceRemoveAllValues(s);
  CFDictionaryRef removed = IOSurfaceCopyAllValues(s);
  printf("attachments_after_remove_null=%d\n", removed == NULL);
  if (removed) CFRelease(removed);
  CFRelease(s);
  return 0;
} }
