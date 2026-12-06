#import "DeskBridge.h"

#include <Limelight.h>

@implementation DeskBridge {
    dispatch_queue_t _queue;
    BOOL _invalidated;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _queue = dispatch_queue_create("dev.moonlightdesk.input", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

// Called on the main thread, like the two send methods, so a key press and
// its release are either both queued or both dropped.
- (void)invalidate {
    _invalidated = YES;
}

- (void)deskSendKey:(int16_t)code down:(BOOL)down modifiers:(int8_t)modifiers {
    if (_invalidated) {
        return;
    }
    dispatch_async(_queue, ^{
        LiSendKeyboardEvent(0x8000 | code, down ? KEY_ACTION_DOWN : KEY_ACTION_UP, modifiers);
    });
}

- (void)deskSendText:(NSString *)text {
    if (_invalidated) {
        return;
    }
    NSData* utf8 = [text dataUsingEncoding:NSUTF8StringEncoding];
    if (utf8.length == 0) {
        return;
    }
    dispatch_async(_queue, ^{
        LiSendUtf8TextEvent(utf8.bytes, (unsigned int)utf8.length);
    });
}

@end
