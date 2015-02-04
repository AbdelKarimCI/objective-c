#import \"MainTabBarController.h\"
#import \"WACDataRepository.h\"
#import \"WACAuthManager.h\"
#import \"ClientsViewController.h\"
#import \"FacturesViewController.h\"
#import \"ProduitsViewController.h\"

@interface MainTabBarController ()
@property (nonatomic, strong) WACDataRepository *repository;
@property (nonatomic, strong) WACAuthManager *authManager;
@end

@implementation MainTabBarController

- (instancetype)initWithRepository:(WACDataRepository *)repository authManager:(WACAuthManager *)authManager {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _repository = repository;
        _authManager = authManager;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSAssert(NO, @"MainTabBarController must be created programmatically");
    return [self initWithRepository:nil authManager:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupTabs];
}

- (void)setupTabs {
    __weak typeof(self) weakSelf = self;

    ClientsViewController *clientsVC = [[ClientsViewController alloc] initWithRepository:self.repository authManager:self.authManager];
    clientsVC.title = NSLocalizedString(@"Clients", nil);
    clientsVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:NSLocalizedString(@"Clients", nil) image:nil tag:0];
    clientsVC.logoutHandler = ^{
        [weakSelf requestLogout];
    };

    FacturesViewController *facturesVC = [[FacturesViewController alloc] initWithRepository:self.repository authManager:self.authManager];
    facturesVC.title = NSLocalizedString(@"Factures", nil);
    facturesVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:NSLocalizedString(@"Factures", nil) image:nil tag:1];
    facturesVC.logoutHandler = ^{
        [weakSelf requestLogout];
    };

    ProduitsViewController *produitsVC = [[ProduitsViewController alloc] initWithRepository:self.repository authManager:self.authManager];
    produitsVC.title = NSLocalizedString(@"Produits", nil);
    produitsVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:NSLocalizedString(@"Produits", nil) image:nil tag:2];
    produitsVC.logoutHandler = ^{
        [weakSelf requestLogout];
    };

    UINavigationController *clientsNav = [[UINavigationController alloc] initWithRootViewController:clientsVC];
    UINavigationController *facturesNav = [[UINavigationController alloc] initWithRootViewController:facturesVC];
    UINavigationController *produitsNav = [[UINavigationController alloc] initWithRootViewController:produitsVC];

    self.viewControllers = @[clientsNav, facturesNav, produitsNav];
}

- (void)requestLogout {
    if ([self.mainDelegate respondsToSelector:@selector(mainTabBarControllerRequestedLogout:)]) {
        [self.mainDelegate mainTabBarControllerRequestedLogout:self];
    }
}

@end
