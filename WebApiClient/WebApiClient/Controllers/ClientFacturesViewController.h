#import <UIKit/UIKit.h>

@class WACDataRepository;
@class WACClient;

typedef void (^WACLogoutHandler)(void);

@interface ClientFacturesViewController : UITableViewController

@property (nonatomic, copy) WACLogoutHandler logoutHandler;

- (instancetype)initWithRepository:(WACDataRepository *)repository
                             client:(WACClient *)client NS_DESIGNATED_INITIALIZER;

@end
