#import \"FacturesViewController.h\"
#import \"WACDataRepository.h\"
#import \"WACAuthManager.h\"
#import \"WACFacture.h\"
#import \"WACClient.h\"
#import \"InvoiceDetailsViewController.h\"

@interface FacturesViewController ()
@property (nonatomic, strong) WACDataRepository *repository;
@property (nonatomic, strong) WACAuthManager *authManager;
@property (nonatomic, copy) NSArray<WACFacture *> *factures;
@property (nonatomic, strong) UIActivityIndicatorView *loadingIndicator;
@end

@implementation FacturesViewController

- (instancetype)initWithRepository:(WACDataRepository *)repository authManager:(WACAuthManager *)authManager {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _repository = repository;
        _authManager = authManager;
        _factures = @[];
        self.title = NSLocalizedString(@"Factures", nil);
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSAssert(NO, @"FacturesViewController must be created programmatically");
    return [self initWithRepository:nil authManager:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configureTableView];
    [self configureNavigationItems];
    [self reloadFacturesForce:NO];
}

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

    UIBarButtonItem *addItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(addFactureTapped:)];
    self.navigationItem.rightBarButtonItem = addItem;
}

#pragma mark - Actions

- (void)refreshTriggered:(id)sender {
    [self reloadFacturesForce:YES];
}

- (void)logoutTapped:(id)sender {
    if (self.logoutHandler) {
        self.logoutHandler();
    }
}

- (void)addFactureTapped:(id)sender {
    [self presentFactureFormWithFacture:nil];
}

#pragma mark - Data

- (void)reloadFacturesForce:(BOOL)force {
    if (!self.refreshControl.refreshing) {
        self.tableView.backgroundView = self.loadingIndicator;
        [self.loadingIndicator startAnimating];
    }
    __weak typeof(self) weakSelf = self;
    [self.repository fetchFacturesWithForceRefresh:force completion:^(NSArray<WACFacture *> *factures, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        [strongSelf.loadingIndicator stopAnimating];
        if (strongSelf.refreshControl.refreshing) {
            [strongSelf.refreshControl endRefreshing];
        }
        if (factures) {
            strongSelf.factures = [factures sortedArrayUsingComparator:^NSComparisonResult(WACFacture *a, WACFacture *b) {
                return [b.number localizedCaseInsensitiveCompare:a.number];
            }];
            [strongSelf.tableView reloadData];
        }
        if (error && factures.count == 0) {
            [strongSelf showError:NSLocalizedString(@"Chargement impossible", nil) message:error.localizedDescription];
        }
        [strongSelf updateBackgroundMessage];
    }];
}

- (void)updateBackgroundMessage {
    if (self.factures.count == 0) {
        UILabel *label = [[UILabel alloc] init];
        label.textAlignment = NSTextAlignmentCenter;
        label.textColor = [UIColor darkGrayColor];
        label.text = NSLocalizedString(@"Aucune facture", nil);
        self.tableView.backgroundView = label;
    } else {
        self.tableView.backgroundView = self.loadingIndicator;
    }
}

#pragma mark - Forms

- (void)presentFactureFormWithFacture:(WACFacture *)facture {
    BOOL isNew = (facture == nil);
    NSString *title = isNew ? NSLocalizedString(@"Nouvelle facture", nil) : NSLocalizedString(@"Modifier la facture", nil);
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Numéro", nil);
        textField.text = facture.number;
        textField.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        textField.enabled = isNew;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Identifiant client", nil);
        textField.text = facture.client.identifier;
        textField.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        textField.enabled = isNew;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Date (YYYY-MM-DD)", nil);
        if (facture.issueDate) {
            textField.text = [[self.class isoDateFormatter] stringFromDate:facture.issueDate];
        }
    }];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Annuler", nil) style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Enregistrer", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        UITextField *numberField = alert.textFields[0];
        UITextField *clientField = alert.textFields[1];
        UITextField *dateField = alert.textFields[2];
        NSString *number = [numberField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        NSString *clientId = [clientField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (number.length == 0 || clientId.length == 0) {
            [strongSelf showError:NSLocalizedString(@"Champs manquants", nil) message:NSLocalizedString(@"Numéro et client sont requis.", nil)];
            return;
        }
        NSDate *date = [[self.class isoDateFormatter] dateFromString:dateField.text];
        if (!date) {
            date = [NSDate date];
        }
        WACClient *client = [[WACClient alloc] initWithIdentifier:clientId name:nil email:nil];
        NSArray *details = facture ? facture.details : @[];
        NSDecimalNumber *total = facture ? facture.totalHT : [NSDecimalNumber zero];
        WACFacture *payload = [[WACFacture alloc] initWithNumber:number issueDate:date client:client details:details totalHT:total];
        [strongSelf saveFacture:payload isNew:isNew];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)saveFacture:(WACFacture *)facture isNew:(BOOL)isNew {
    __weak typeof(self) weakSelf = self;
    [self.repository saveFacture:facture isNew:isNew completion:^(WACFacture *result, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (error) {
            [strongSelf showError:NSLocalizedString(@"Echec", nil) message:error.localizedDescription];
        }
        [strongSelf reloadFacturesForce:YES];
    }];
}

- (void)deleteFactureAtIndexPath:(NSIndexPath *)indexPath {
    WACFacture *facture = self.factures[indexPath.row];
    __weak typeof(self) weakSelf = self;
    [self.repository deleteFacture:facture completion:^(BOOL success, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!success) {
            [strongSelf showError:NSLocalizedString(@"Echec", nil) message:error.localizedDescription];
        }
        [strongSelf reloadFacturesForce:YES];
    }];
}

#pragma mark - Table view

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.factures.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"FactureCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    WACFacture *facture = self.factures[indexPath.row];
    cell.textLabel.text = facture.number;
    NSString *subtitle = facture.client.identifier ?: @"";
    if (facture.issueDate) {
        NSString *dateString = [[self.class isoDateFormatter] stringFromDate:facture.issueDate];
        subtitle = [NSString stringWithFormat:@"%@  %@", subtitle, dateString];
    }
    cell.detailTextLabel.text = subtitle;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    WACFacture *facture = self.factures[indexPath.row];
    InvoiceDetailsViewController *controller = [[InvoiceDetailsViewController alloc] initWithRepository:self.repository facture:facture];
    controller.logoutHandler = self.logoutHandler;
    [self.navigationController pushViewController:controller animated:YES];
}

- (NSArray<UITableViewRowAction *> *)tableView:(UITableView *)tableView editActionsForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewRowAction *editAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleNormal title:NSLocalizedString(@"Modifier", nil) handler:^(UITableViewRowAction *action, NSIndexPath *indexPath) {
        WACFacture *facture = self.factures[indexPath.row];
        [self presentFactureFormWithFacture:facture];
    }];
    editAction.backgroundColor = [UIColor colorWithRed:0.20f green:0.60f blue:0.86f alpha:1.0f];

    UITableViewRowAction *deleteAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleDestructive title:NSLocalizedString(@"Supprimer", nil) handler:^(UITableViewRowAction *action, NSIndexPath *indexPath) {
        [self deleteFactureAtIndexPath:indexPath];
    }];
    return @[deleteAction, editAction];
}

#pragma mark - Helpers

- (void)showError:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"OK", nil) style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

+ (NSDateFormatter *)isoDateFormatter {
    static NSDateFormatter *formatter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        formatter.timeZone = [NSTimeZone timeZoneWithAbbreviation:@"UTC"];
        formatter.dateFormat = @"yyyy-MM-dd";
    });
    return formatter;
}

@end
