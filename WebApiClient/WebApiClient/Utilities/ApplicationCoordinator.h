#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface ApplicationCoordinator : NSObject

- (instancetype)initWithWindow:(UIWindow *)window;
- (void)start;
- (BOOL)handleShortcutItem:(UIApplicationShortcutItem *)shortcutItem;
- (BOOL)continueUserActivity:(NSUserActivity *)activity;

@end
