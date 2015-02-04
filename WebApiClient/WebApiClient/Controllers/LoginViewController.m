#import \"LoginViewController.h\"
#import \"WACAuthManager.h\"
#import \"WACApiConfigStore.h\"

@interface LoginViewController () <UITextFieldDelegate>
@property (nonatomic, strong) WACAuthManager *authManager;
@property (nonatomic, strong) UILabel *messageLabel;
@property (nonatomic, strong) UITextField *usernameField;
@property (nonatomic, strong) UITextField *passwordField;
@property (nonatomic, strong) UIButton *loginButton;
@property (nonatomic, strong) UIButton *configureButton;
@property (nonatomic, strong) UIActivityIndicatorView *activityIndicator;
@end

@implementation LoginViewController

- (instancetype)initWithAuthManager:(WACAuthManager *)authManager {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _authManager = authManager;
        self.title = NSLocalizedString(@"Connexion", nil);
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSAssert(NO, @"LoginViewController must be created programmatically");
    return [self initWithAuthManager:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    [self buildInterface];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self updateMessageLabel];
}

- (void)setSessionMessage:(NSString *)sessionMessage {
    _sessionMessage = [sessionMessage copy];
    [self updateMessageLabel];
}

#pragma mark - UI Construction

- (void)buildInterface {
    UILabel *messageLabel = [[UILabel alloc] init];
    messageLabel.translatesAutoresizingMaskIntoConstraints = NO;
    messageLabel.textColor = [UIColor darkGrayColor];
    messageLabel.numberOfLines = 0;
    [self.view addSubview:messageLabel];
    self.messageLabel = messageLabel;

    UITextField *usernameField = [[UITextField alloc] init];
    usernameField.translatesAutoresizingMaskIntoConstraints = NO;
    usernameField.placeholder = NSLocalizedString(@"Nom d'utilisateur", nil);
    usernameField.borderStyle = UITextBorderStyleRoundedRect;
    usernameField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    usernameField.autocorrectionType = UITextAutocorrectionTypeNo;
    usernameField.delegate = self;
    usernameField.returnKeyType = UIReturnKeyNext;
    [self.view addSubview:usernameField];
    self.usernameField = usernameField;

    UITextField *passwordField = [[UITextField alloc] init];
    passwordField.translatesAutoresizingMaskIntoConstraints = NO;
    passwordField.placeholder = NSLocalizedString(@"Mot de passe", nil);
    passwordField.borderStyle = UITextBorderStyleRoundedRect;
    passwordField.secureTextEntry = YES;
    passwordField.delegate = self;
    passwordField.returnKeyType = UIReturnKeyGo;
    [self.view addSubview:passwordField];
    self.passwordField = passwordField;

    UIButton *loginButton = [UIButton buttonWithType:UIButtonTypeSystem];
    loginButton.translatesAutoresizingMaskIntoConstraints = NO;
    [loginButton setTitle:NSLocalizedString(@"Connexion", nil) forState:UIControlStateNormal];
    [loginButton addTarget:self action:@selector(loginTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:loginButton];
    self.loginButton = loginButton;

    UIButton *configureButton = [UIButton buttonWithType:UIButtonTypeSystem];
    configureButton.translatesAutoresizingMaskIntoConstraints = NO;
    [configureButton setTitle:NSLocalizedString(@"Configurer l'URL de l'API", nil) forState:UIControlStateNormal];
    [configureButton addTarget:self action:@selector(configureTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:configureButton];
    self.configureButton = configureButton;

    UIActivityIndicatorView *indicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
    indicator.translatesAutoresizingMaskIntoConstraints = NO;
    indicator.hidesWhenStopped = YES;
    [self.view addSubview:indicator];
    self.activityIndicator = indicator;

    UILayoutGuide *guide = self.view.layoutMarginsGuide;
    [NSLayoutConstraint activateConstraints:@[
        [messageLabel.topAnchor constraintEqualToAnchor:guide.topAnchor constant:40.0],
        [messageLabel.leadingAnchor constraintEqualToAnchor:guide.leadingAnchor],
        [messageLabel.trailingAnchor constraintEqualToAnchor:guide.trailingAnchor],

        [usernameField.topAnchor constraintEqualToAnchor:messageLabel.bottomAnchor constant:20.0],
        [usernameField.leadingAnchor constraintEqualToAnchor:guide.leadingAnchor],
        [usernameField.trailingAnchor constraintEqualToAnchor:guide.trailingAnchor],
        [usernameField.heightAnchor constraintEqualToConstant:44.0],

        [passwordField.topAnchor constraintEqualToAnchor:usernameField.bottomAnchor constant:12.0],
        [passwordField.leadingAnchor constraintEqualToAnchor:guide.leadingAnchor],
        [passwordField.trailingAnchor constraintEqualToAnchor:guide.trailingAnchor],
        [passwordField.heightAnchor constraintEqualToConstant:44.0],

        [loginButton.topAnchor constraintEqualToAnchor:passwordField.bottomAnchor constant:24.0],
        [loginButton.leadingAnchor constraintEqualToAnchor:guide.leadingAnchor],

        [configureButton.topAnchor constraintEqualToAnchor:loginButton.bottomAnchor constant:16.0],
        [configureButton.leadingAnchor constraintEqualToAnchor:guide.leadingAnchor],

        [indicator.centerYAnchor constraintEqualToAnchor:loginButton.centerYAnchor],
        [indicator.leadingAnchor constraintEqualToAnchor:loginButton.trailingAnchor constant:12.0]
    ]];
}

#pragma mark - Actions

- (void)loginTapped:(id)sender {
    NSString *username = self.usernameField.text;
    NSString *password = self.passwordField.text;
    if (username.length == 0 || password.length == 0) {
        [self showAlertWithTitle:NSLocalizedString(@"Erreur", nil) message:NSLocalizedString(@"Veuillez saisir vos identifiants.", nil)];
        return;
    }
    [self setLoading:YES];
    __weak typeof(self) weakSelf = self;
    [self.authManager loginWithUsername:username password:password completion:^(BOOL success, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        [strongSelf setLoading:NO];
        if (success) {
            if ([strongSelf.delegate respondsToSelector:@selector(loginViewControllerDidAuthenticate:)]) {
                [strongSelf.delegate loginViewControllerDidAuthenticate:strongSelf];
            }
        } else {
            NSString *message = error.localizedDescription ?: NSLocalizedString(@"Connexion impossible.", nil);
            [strongSelf showAlertWithTitle:NSLocalizedString(@"Erreur d'authentification", nil) message:message];
        }
    }];
}

- (void)configureTapped:(id)sender {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"URL de l'API", nil)
                                                                   message:NSLocalizedString(@"Saisissez l'adresse de base du service Web.", nil)
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.text = [WACApiConfigStore currentBaseURL];
        textField.keyboardType = UIKeyboardTypeURL;
        textField.autocapitalizationType = UITextAutocapitalizationTypeNone;
        textField.autocorrectionType = UITextAutocorrectionTypeNo;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Annuler", nil) style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Enregistrer", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        UITextField *textField = alert.textFields.firstObject;
        if (![WACApiConfigStore saveBaseURL:textField.text]) {
            [self showAlertWithTitle:NSLocalizedString(@"URL invalide", nil) message:NSLocalizedString(@"La valeur saisie n'est pas une URL valide.", nil)];
        }
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - Helpers

- (void)setLoading:(BOOL)loading {
    self.loginButton.enabled = !loading;
    self.configureButton.enabled = !loading;
    self.usernameField.enabled = !loading;
    self.passwordField.enabled = !loading;
    if (loading) {
        [self.activityIndicator startAnimating];
    } else {
        [self.activityIndicator stopAnimating];
    }
}

- (void)updateMessageLabel {
    if (!self.messageLabel) {
        return;
    }
    NSString *baseURL = [WACApiConfigStore currentBaseURL];
    NSMutableArray *lines = [NSMutableArray array];
    if (self.sessionMessage.length > 0) {
        [lines addObject:self.sessionMessage];
    }
    if (baseURL.length > 0) {
        NSString *info = [NSString stringWithFormat:NSLocalizedString(@"Service : %@", nil), baseURL];
        [lines addObject:info];
    }
    self.messageLabel.text = [lines componentsJoinedByString:@"\n"];
}

- (void)showAlertWithTitle:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"OK", nil) style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - UITextFieldDelegate

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    if (textField == self.usernameField) {
        [self.passwordField becomeFirstResponder];
    } else if (textField == self.passwordField) {
        [textField resignFirstResponder];
        [self loginTapped:self.loginButton];
    }
    return YES;
}

@end
