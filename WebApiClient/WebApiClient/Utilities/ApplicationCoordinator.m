#import \"ApplicationCoordinator.h\"
#import \"WACAuthManager.h\"
#import \"WACDataRepository.h\"
#import \"WACSessionEvents.h\"
#import \"Controllers/LoginViewController.h\"
#import \"Controllers/MainTabBarController.h\"

@interface ApplicationCoordinator () <LoginViewControllerDelegate, MainTabBarControllerDelegate>
@property (nonatomic, strong) UIWindow *window;
@property (nonatomic, strong) UINavigationController *navigationController;
@property (nonatomic, strong) WACAuthManager *authManager;
@property (nonatomic, strong) WACDataRepository *repository;
@property (nonatomic, strong) NSArray<NSUserActivity *> *registeredActivities;
@property (nonatomic, strong) UIApplicationShortcutItem *pendingShortcutItem;
@property (nonatomic, strong) NSUserActivity *pendingUserActivity;
@property (nonatomic, assign) BOOL presentingLogin;
@end

@implementation ApplicationCoordinator

- (instancetype)initWithWindow:(UIWindow *)window {
    self = [super init];
    if (self) {
        _window = window;
        _authManager = [[WACAuthManager alloc] init];
        _repository = [[WACDataRepository alloc] init];
    }
    return self;
}

- (void)dealloc {
    [self invalidateRegisteredActivities];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)start {
    self.navigationController = [[UINavigationController alloc] init];
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.window.rootViewController = self.navigationController;
    [self registerForNotifications];

    if ([self.authManager hasValidToken]) {
        [self showMainInterfaceAnimated:NO];
    } else {
        [self showLoginAnimated:NO reason:nil];
    }
}

#pragma mark - Notifications

- (void)registerForNotifications {
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self selector:@selector(handleSessionExpired:) name:WACSessionExpiredNotification object:nil];
    [center addObserver:self selector:@selector(handleLoggedOut:) name:WACAuthManagerDidLogoutNotification object:nil];
}

- (void)handleSessionExpired:(NSNotification *)notification {
    if (self.presentingLogin) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self showLoginAnimated:YES reason:NSLocalizedString(@"Votre session a expiré. Veuillez vous reconnecter.", nil)];
    });
}

- (void)handleLoggedOut:(NSNotification *)notification {
    if (self.presentingLogin) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self showLoginAnimated:YES reason:nil];
    });
}

#pragma mark - Flow control

- (void)showLoginAnimated:(BOOL)animated reason:(NSString *)reason {
    [self invalidateRegisteredActivities];
    self.presentingLogin = YES;
    LoginViewController *login = [[LoginViewController alloc] initWithAuthManager:self.authManager];
    login.delegate = self;
    login.sessionMessage = reason;
    [self.navigationController setViewControllers:@[login] animated:NO];
    if (animated) {
        [UIView transitionWithView:self.navigationController.view duration:0.25 options:UIViewAnimationOptionTransitionFlipFromLeft animations:nil completion:nil];
    }
}

- (void)showMainInterfaceAnimated:(BOOL)animated {
    self.presentingLogin = NO;
    MainTabBarController *tabBar = [[MainTabBarController alloc] initWithRepository:self.repository authManager:self.authManager];
    tabBar.mainDelegate = self;
    [self.navigationController setViewControllers:@[tabBar] animated:NO];
    [self registerUserActivitiesForTabBar:tabBar];
    [self applyPendingInteractionsIfNeeded];
    if (animated) {
        [UIView transitionWithView:self.navigationController.view duration:0.25 options:UIViewAnimationOptionTransitionCrossDissolve animations:nil completion:nil];
    }
}

#pragma mark - LoginViewControllerDelegate

- (void)loginViewControllerDidAuthenticate:(LoginViewController *)controller {
    [self showMainInterfaceAnimated:YES];
}

#pragma mark - MainTabBarControllerDelegate

- (void)mainTabBarControllerRequestedLogout:(MainTabBarController *)controller {
    [self.authManager logout];
    [self showLoginAnimated:YES reason:nil];
}

- (BOOL)handleShortcutItem:(UIApplicationShortcutItem *)shortcutItem {
    if (!shortcutItem) {
        return NO;
    }
    self.pendingShortcutItem = shortcutItem;
    [self applyPendingShortcutIfNeeded];
    return (self.pendingShortcutItem == nil);
}

- (BOOL)continueUserActivity:(NSUserActivity *)activity {
    if (!activity) {
        return NO;
    }
    self.pendingUserActivity = activity;
    [self applyPendingUserActivityIfNeeded];
    return (self.pendingUserActivity == nil);
}

- (void)applyPendingInteractionsIfNeeded {
    [self applyPendingShortcutIfNeeded];
    [self applyPendingUserActivityIfNeeded];
}

- (void)applyPendingShortcutIfNeeded {
    if (!self.pendingShortcutItem || self.presentingLogin) {
        return;
    }
    MainTabBarController *tabBar = [self currentMainTabBarController];
    if (!tabBar) {
        return;
    }
    if ([self applyShortcutItem:self.pendingShortcutItem toTabBar:tabBar]) {
        self.pendingShortcutItem = nil;
    }
}

- (void)applyPendingUserActivityIfNeeded {
    if (!self.pendingUserActivity || self.presentingLogin) {
        return;
    }
    MainTabBarController *tabBar = [self currentMainTabBarController];
    if (!tabBar) {
        return;
    }
    if ([self applyUserActivity:self.pendingUserActivity toTabBar:tabBar]) {
        self.pendingUserActivity = nil;
    }
}

- (BOOL)applyShortcutItem:(UIApplicationShortcutItem *)shortcutItem toTabBar:(MainTabBarController *)tabBar {
    if (!shortcutItem || !tabBar) {
        return NO;
    }
    NSString *identifier = shortcutItem.userInfo[@"section"];
    if (identifier.length == 0) {
        identifier = shortcutItem.type;
    }
    return [self selectSectionIdentifier:identifier onTabBar:tabBar];
}

- (BOOL)applyUserActivity:(NSUserActivity *)activity toTabBar:(MainTabBarController *)tabBar {
    if (!activity || !tabBar) {
        return NO;
    }
    NSString *identifier = activity.userInfo[@"section"];
    if (identifier.length == 0) {
        identifier = activity.activityType;
    }
    return [self selectSectionIdentifier:identifier onTabBar:tabBar];
}

- (BOOL)selectSectionIdentifier:(NSString *)identifier onTabBar:(MainTabBarController *)tabBar {
    if (identifier.length == 0) {
        return NO;
    }
    NSString *token = identifier.lowercaseString;
    NSUInteger tabIndex = NSNotFound;
    if ([token containsString:@"invoice"] || [token containsString:@"facture"]) {
        tabIndex = 1;
    } else if ([token containsString:@"client"]) {
        tabIndex = 0;
    } else if ([token containsString:@"produit"] || [token containsString:@"product"]) {
        tabIndex = 2;
    }
    if (tabIndex == NSNotFound || tabIndex >= tabBar.viewControllers.count) {
        return NO;
    }
    tabBar.selectedIndex = tabIndex;
    UIViewController *selected = tabBar.selectedViewController;
    if ([selected isKindOfClass:[UINavigationController class]]) {
        [(UINavigationController *)selected popToRootViewControllerAnimated:NO];
    }
    return YES;
}

- (MainTabBarController *)currentMainTabBarController {
    UIViewController *controller = self.navigationController.viewControllers.firstObject;
    if ([controller isKindOfClass:[MainTabBarController class]]) {
        return (MainTabBarController *)controller;
    }
    return nil;
}

- (void)registerUserActivitiesForTabBar:(MainTabBarController *)tabBar {
    [self invalidateRegisteredActivities];
    NSMutableArray<NSUserActivity *> *activities = [NSMutableArray array];
    NSUserActivity *invoices = [self userActivityWithType:@"com.example.WebApiClient.activity.invoices"
                                                    title:NSLocalizedString(@"Factures", nil)
                                                  section:@"invoices"];
    NSUserActivity *clients = [self userActivityWithType:@"com.example.WebApiClient.activity.clients"
                                                   title:NSLocalizedString(@"Clients", nil)
                                                 section:@"clients"];
    if (invoices) {
        [activities addObject:invoices];
    }
    if (clients) {
        [activities addObject:clients];
    }
    for (NSUserActivity *activity in activities) {
        [activity becomeCurrent];
    }
    self.registeredActivities = activities;
}

- (NSUserActivity *)userActivityWithType:(NSString *)type title:(NSString *)title section:(NSString *)section {
    NSUserActivity *activity = [[NSUserActivity alloc] initWithActivityType:type];
    activity.title = title;
    if (section.length > 0) {
        activity.userInfo = @{@"section": section};
    }
    activity.eligibleForSearch = YES;
    if (@available(iOS 12.0, *)) {
        activity.eligibleForPrediction = YES;
        activity.suggestedInvocationPhrase = title;
    }
    activity.persistentIdentifier = type;
    return activity;
}

- (void)invalidateRegisteredActivities {
    for (NSUserActivity *activity in self.registeredActivities) {
        [activity invalidate];
    }
    self.registeredActivities = nil;
}

@end
