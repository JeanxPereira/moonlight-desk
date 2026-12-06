#import "DeskHosts.h"
#import "AppDelegate.h"
#import "DataManager.h"

@import DeskUI;

@implementation DeskHosts

+ (NSArray<NSDictionary<NSString*, NSString*>*>*)savedHosts {
    NSMutableArray<NSDictionary<NSString*, NSString*>*>* hosts = [NSMutableArray array];
    DataManager* dataManager = [[DataManager alloc] init];
    for (TemporaryHost* host in [dataManager getHosts]) {
        // Pair state is only known after polling, but the app list of a paired host is saved
        if (host.appList.count > 0 && host.uuid != nil && host.name != nil) {
            [hosts addObject:@{@"uuid": host.uuid, @"name": host.name}];
        }
    }
    [hosts sortUsingComparator:^NSComparisonResult(NSDictionary<NSString*, NSString*>* a, NSDictionary<NSString*, NSString*>* b) {
        return [a[@"name"] localizedCaseInsensitiveCompare:b[@"name"]];
    }];
    return hosts;
}

+ (void)requestDirectConnectToUuid:(NSString*)uuid {
    AppDelegate* delegate = (AppDelegate*)[UIApplication sharedApplication].delegate;
    delegate.pcUuidToLoad = uuid;
    delegate.directConnect = YES;
    [[NSNotificationCenter defaultCenter] postNotificationName:DeskDirectConnect.requestedNotification object:nil];
}

@end
