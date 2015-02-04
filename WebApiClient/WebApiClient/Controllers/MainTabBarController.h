#import <UIKit/UIKit.h>

@class WACDataRepository;
@class WACAuthManager;
@class MainTabBarController;

@protocol MainTabBarControllerDelegate <NSObject>
- (void)mainTabBarControllerRequestedLogout:(MainTabBarController *)controller;
@end

@interface MainTabBarController : UITabBarController

@property (nonatomic, weak) id<MainTabBarControllerDelegate> mainDelegate;

- (instancetype)initWithRepository:(WACDataRepository *)repository
                        authManager:(WACAuthManager *)authManager NS_DESIGNATED_INITIALIZER;

@end
