#import \"AppDelegate.h\"
#import \"Utilities/ApplicationCoordinator.h\"

@implementation AppDelegate {
    ApplicationCoordinator *_coordinator;
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    _coordinator = [[ApplicationCoordinator alloc] initWithWindow:self.window];
    [_coordinator start];
    [self.window makeKeyAndVisible];
    return YES;
}

@end
