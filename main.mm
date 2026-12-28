#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#include "cheat.hpp"

__attribute__((constructor))
static void sr_init() {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{
        SR::OverlayStart();
        SR::Start();
    });
}
