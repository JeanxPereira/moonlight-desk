#import <Foundation/Foundation.h>

@import DeskUI;

// Delivers what the Desk keyboard produces to the host, in order, off the main thread.
@interface DeskBridge : NSObject <DeskInputSink>

// After this, deskSendKey and deskSendText do nothing.
- (void)invalidate;

@end
