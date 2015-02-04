#import \"ClientFacturesViewController.h\"
#import \"WACDataRepository.h\"
#import \"WACClient.h\"
#import \"WACFacture.h\"
#import \"InvoiceDetailsViewController.h\"

@interface ClientFacturesViewController ()
@property (nonatomic, strong) WACDataRepository *repository;
@property (nonatomic, strong) WACClient *client;
@property (nonatomic, copy) NSArray<WACFacture *> *factures;
@property (nonatomic, strong) UIActivityIndicatorView *loadingIndicator;
@end

@implementation ClientFacturesViewController

- (instancetype)initWithRepository:(WACDataRepository *)repository client:(WACClient *)client {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _repository = repository;
        _client = [client copy];
        _factures = @[];
        self.title = [client displayName];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSAssert(NO, @"ClientFacturesViewController must be created programmatically");
    return [self initWithRepository:nil client:nil];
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
    UIBarButtonItem *addItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(addFactureTapped:)];
    self.navigationItem.rightBarButtonItem = addItem;
}

#pragma mark - Actions

- (void)refreshTriggered:(id)sender {
    [self reloadFacturesForce:YES];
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
    [self.repository fetchFacturesForClientIdentifier:self.client.identifier forceRefresh:force completion:^(NSArray<WACFacture *> *factures, NSError *error) {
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
        label.numberOfLines = 0;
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
        textField.placeholder = NSLocalizedString(@"Date (YYYY-MM-DD)", nil);
        if (facture.issueDate) {
            NSDateFormatter *formatter = [self.class isoDateFormatter];
            textField.text = [formatter stringFromDate:facture.issueDate];
        }
    }];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Annuler", nil) style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Enregistrer", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        UITextField *numberField = alert.textFields[0];
        UITextField *dateField = alert.textFields[1];
        NSString *number = [numberField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (number.length == 0) {
            [strongSelf showError:NSLocalizedString(@"Numéro manquant", nil) message:NSLocalizedString(@"Le numéro de facture est requis.", nil)];
            return;
        }
        NSDate *date = [self.class dateFromString:dateField.text];
        if (!date) {
            date = [NSDate date];
        }
        NSArray *details = facture ? facture.details : @[];
        NSDecimalNumber *total = facture ? facture.totalHT : [NSDecimalNumber zero];
        WACFacture *payload = [[WACFacture alloc] initWithNumber:number issueDate:date client:self.client details:details totalHT:total];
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
    NSString *dateString = @"";
    if (facture.issueDate) {
        dateString = [[self.class isoDateFormatter] stringFromDate:facture.issueDate];
    }
    cell.detailTextLabel.text = dateString;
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

+ (NSDate *)dateFromString:(NSString *)value {
    if (value.length == 0) {
        return nil;
    }
    return [[self isoDateFormatter] dateFromString:value];
}

- (void)showError:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"OK", nil) style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
