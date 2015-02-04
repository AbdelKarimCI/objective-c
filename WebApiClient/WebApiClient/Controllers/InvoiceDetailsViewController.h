#import <UIKit/UIKit.h>

@class WACDataRepository;
@class WACFacture;

typedef void (^WACLogoutHandler)(void);

@interface InvoiceDetailsViewController : UITableViewController

@property (nonatomic, copy) WACLogoutHandler logoutHandler;

- (instancetype)initWithRepository:(WACDataRepository *)repository
                           facture:(WACFacture *)facture NS_DESIGNATED_INITIALIZER;

@end
