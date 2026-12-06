#import <Foundation/Foundation.h>

// What the App Intents need from the app, without exposing its model classes to Swift.
@interface DeskHosts : NSObject

// Saved hosts that have been paired, sorted by name. Each entry has "uuid" and "name".
+ (NSArray<NSDictionary<NSString*, NSString*>*>*)savedHosts;

// Asks the app to stream this host as soon as its main screen is showing.
+ (void)requestDirectConnectToUuid:(NSString*)uuid;

@end
