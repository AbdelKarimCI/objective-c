#import <UIKit/UIKit.h>

@class WACDataRepository;
@class WACAuthManager;
@class WACClient;

typedef void (^WACLogoutHandler)(void);

typedef void (^WACClientSelectionHandler)(WACClient *client);

@interface ClientsViewController : UITableViewController

@property (nonatomic, copy) WACLogoutHandler logoutHandler;

- (instancetype)initWithRepository:(WACDataRepository *)repository
                        authManager:(WACAuthManager *)authManager NS_DESIGNATED_INITIALIZER;

@end
