#import <UIKit/UIKit.h>

@class WACAuthManager;

@protocol LoginViewControllerDelegate;

@interface LoginViewController : UIViewController

@property (nonatomic, weak) id<LoginViewControllerDelegate> delegate;
@property (nonatomic, copy) NSString *sessionMessage;

- (instancetype)initWithAuthManager:(WACAuthManager *)authManager NS_DESIGNATED_INITIALIZER;

@end

@protocol LoginViewControllerDelegate <NSObject>
- (void)loginViewControllerDidAuthenticate:(LoginViewController *)controller;
@end
