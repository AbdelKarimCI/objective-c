#import <UIKit/UIKit.h>

@class WACDataRepository;
@class WACAuthManager;

typedef void (^WACLogoutHandler)(void);

@interface ProduitsViewController : UITableViewController

@property (nonatomic, copy) WACLogoutHandler logoutHandler;

- (instancetype)initWithRepository:(WACDataRepository *)repository
                        authManager:(WACAuthManager *)authManager NS_DESIGNATED_INITIALIZER;

@end
