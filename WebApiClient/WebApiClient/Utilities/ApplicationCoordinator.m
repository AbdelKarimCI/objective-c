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

@end
