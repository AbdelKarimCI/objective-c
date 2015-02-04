#import \"ClientsViewController.h\"
#import \"WACDataRepository.h\"
#import \"WACAuthManager.h\"
#import \"WACClient.h\"
#import \"ClientFacturesViewController.h\"
#import \"WACApiConfigStore.h\"

@interface ClientsViewController ()
@property (nonatomic, strong) WACDataRepository *repository;
@property (nonatomic, strong) WACAuthManager *authManager;
@property (nonatomic, copy) NSArray<WACClient *> *clients;
@property (nonatomic, strong) UIActivityIndicatorView *loadingIndicator;
@end

@implementation ClientsViewController

- (instancetype)initWithRepository:(WACDataRepository *)repository authManager:(WACAuthManager *)authManager {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _repository = repository;
        _authManager = authManager;
        _clients = @[];
        self.title = NSLocalizedString(@"Clients", nil);
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSAssert(NO, @"ClientsViewController must be created programmatically");
    return [self initWithRepository:nil authManager:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configureTableView];
    [self configureNavigationItems];
    [self fetchClientsForce:NO];
}

#pragma mark - Setup

- (void)configureTableView {
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    UIRefreshControl *refresh = [[UIRefreshControl alloc] init];
    [refresh addTarget:self action:@selector(refreshTriggered:) forControlEvents:UIControlEventValueChanged];
    self.refreshControl = refresh;

    UIActivityIndicatorView *indicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
    indicator.hidesWhenStopped = YES;
    self.tableView.backgroundView = indicator;
    self.loadingIndicator = indicator;
}

- (void)configureNavigationItems {
    UIBarButtonItem *logoutItem = [[UIBarButtonItem alloc] initWithTitle:NSLocalizedString(@"Déconnexion", nil) style:UIBarButtonItemStylePlain target:self action:@selector(logoutTapped:)];
    self.navigationItem.leftBarButtonItem = logoutItem;

    UIBarButtonItem *addItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(addClientTapped:)];
    UIBarButtonItem *settingsItem = [[UIBarButtonItem alloc] initWithTitle:NSLocalizedString(@"API", nil) style:UIBarButtonItemStylePlain target:self action:@selector(editApiTapped:)];
    self.navigationItem.rightBarButtonItems = @[addItem, settingsItem];
}

#pragma mark - Actions

- (void)refreshTriggered:(id)sender {
    [self fetchClientsForce:YES];
}

- (void)logoutTapped:(id)sender {
    if (self.logoutHandler) {
        self.logoutHandler();
    }
}

- (void)addClientTapped:(id)sender {
    [self presentClientFormWithClient:nil];
}

- (void)editApiTapped:(id)sender {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"URL de l'API", nil)
                                                                   message:NSLocalizedString(@"Saisissez l'adresse du service.", nil)
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.text = [WACApiConfigStore currentBaseURL];
        textField.keyboardType = UIKeyboardTypeURL;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Annuler", nil) style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Enregistrer", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        UITextField *textField = alert.textFields.firstObject;
        if (![WACApiConfigStore saveBaseURL:textField.text]) {
            [self showError:NSLocalizedString(@"URL invalide", nil) message:NSLocalizedString(@"Veuillez saisir une URL valide.", nil)];
        }
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - Data

- (void)fetchClientsForce:(BOOL)force {
    if (!self.refreshControl.refreshing) {
        self.tableView.backgroundView = self.loadingIndicator;
        [self.loadingIndicator startAnimating];
    }
    __weak typeof(self) weakSelf = self;
    [self.repository fetchClientsWithForceRefresh:force completion:^(NSArray<WACClient *> *clients, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        [strongSelf.loadingIndicator stopAnimating];
        if (strongSelf.refreshControl.refreshing) {
            [strongSelf.refreshControl endRefreshing];
        }
        if (clients) {
            strongSelf.clients = [clients sortedArrayUsingComparator:^NSComparisonResult(WACClient *a, WACClient *b) {
                return [[a displayName] localizedCaseInsensitiveCompare:[b displayName]];
            }];
            [strongSelf.tableView reloadData];
        }
        if (error && clients.count == 0) {
            [strongSelf showError:NSLocalizedString(@"Chargement impossible", nil) message:error.localizedDescription];
        }
        [strongSelf updateBackgroundMessage];
    }];
}

- (void)updateBackgroundMessage {
    if (self.clients.count == 0) {
        UILabel *label = [[UILabel alloc] init];
        label.text = NSLocalizedString(@"Aucun client disponible", nil);
        label.textColor = [UIColor darkGrayColor];
        label.textAlignment = NSTextAlignmentCenter;
        label.numberOfLines = 0;
        self.tableView.backgroundView = label;
    } else {
        self.tableView.backgroundView = self.loadingIndicator;
    }
}

#pragma mark - Forms

- (void)presentClientFormWithClient:(WACClient *)client {
    BOOL isNew = (client == nil);
    NSString *title = isNew ? NSLocalizedString(@"Nouveau client", nil) : NSLocalizedString(@"Modifier le client", nil);
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Identifiant", nil);
        textField.text = client.identifier;
        textField.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        textField.enabled = isNew;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Nom", nil);
        textField.text = client.name;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Email", nil);
        textField.text = client.email;
        textField.keyboardType = UIKeyboardTypeEmailAddress;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Annuler", nil) style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Enregistrer", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        UITextField *idField = alert.textFields[0];
        UITextField *nameField = alert.textFields[1];
        UITextField *emailField = alert.textFields[2];
        NSString *identifier = [idField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (identifier.length == 0) {
            [strongSelf showError:NSLocalizedString(@"Identifiant manquant", nil) message:NSLocalizedString(@"L'identifiant est requis.", nil)];
            return;
        }
        WACClient *payload = [[WACClient alloc] initWithIdentifier:identifier name:nameField.text email:emailField.text];
        [strongSelf saveClient:payload isNew:isNew];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)saveClient:(WACClient *)client isNew:(BOOL)isNew {
    __weak typeof(self) weakSelf = self;
    [self.repository saveClient:client isNew:isNew completion:^(WACClient *result, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (error) {
            [strongSelf showError:NSLocalizedString(@"Echec", nil) message:error.localizedDescription];
        }
        [strongSelf fetchClientsForce:YES];
    }];
}

- (void)deleteClientAtIndexPath:(NSIndexPath *)indexPath {
    WACClient *client = self.clients[indexPath.row];
    __weak typeof(self) weakSelf = self;
    [self.repository deleteClient:client completion:^(BOOL success, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!success) {
            [strongSelf showError:NSLocalizedString(@"Echec", nil) message:error.localizedDescription];
        }
        [strongSelf fetchClientsForce:YES];
    }];
}

#pragma mark - TableView

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.clients.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"ClientCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    WACClient *client = self.clients[indexPath.row];
    cell.textLabel.text = [client displayName];
    cell.detailTextLabel.text = client.email.length > 0 ? client.email : client.identifier;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    WACClient *client = self.clients[indexPath.row];
    ClientFacturesViewController *controller = [[ClientFacturesViewController alloc] initWithRepository:self.repository client:client];
    controller.logoutHandler = self.logoutHandler;
    [self.navigationController pushViewController:controller animated:YES];
}

- (NSArray<UITableViewRowAction *> *)tableView:(UITableView *)tableView editActionsForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewRowAction *editAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleNormal title:NSLocalizedString(@"Modifier", nil) handler:^(UITableViewRowAction *action, NSIndexPath *indexPath) {
        WACClient *client = self.clients[indexPath.row];
        [self presentClientFormWithClient:client];
    }];
    editAction.backgroundColor = [UIColor colorWithRed:0.20f green:0.60f blue:0.86f alpha:1.0f];

    UITableViewRowAction *deleteAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleDestructive title:NSLocalizedString(@"Supprimer", nil) handler:^(UITableViewRowAction *action, NSIndexPath *indexPath) {
        [self deleteClientAtIndexPath:indexPath];
    }];
    return @[deleteAction, editAction];
}

#pragma mark - Helpers

- (void)showError:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"OK", nil) style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
