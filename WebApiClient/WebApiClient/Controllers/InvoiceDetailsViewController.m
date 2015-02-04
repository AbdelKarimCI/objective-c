#import \"InvoiceDetailsViewController.h\"
#import \"WACDataRepository.h\"
#import \"WACFacture.h\"
#import \"WACDetailFacture.h\"
#import \"WACProduit.h\"

@interface InvoiceDetailsViewController ()
@property (nonatomic, strong) WACDataRepository *repository;
@property (nonatomic, strong) WACFacture *facture;
@property (nonatomic, copy) NSArray<WACDetailFacture *> *details;
@property (nonatomic, strong) UIActivityIndicatorView *loadingIndicator;
@property (nonatomic, strong) UILabel *headerLabel;
@end

@implementation InvoiceDetailsViewController

- (instancetype)initWithRepository:(WACDataRepository *)repository facture:(WACFacture *)facture {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _repository = repository;
        _facture = [facture copy];
        _details = @[];
        self.title = facture.number;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSAssert(NO, @"InvoiceDetailsViewController must be created programmatically");
    return [self initWithRepository:nil facture:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configureTableView];
    [self configureNavigationItems];
    [self refreshDetailsForce:NO];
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

    UILabel *header = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.tableView.bounds.size.width, 60.0)];
    header.numberOfLines = 0;
    header.textAlignment = NSTextAlignmentCenter;
    header.textColor = [UIColor darkGrayColor];
    header.font = [UIFont systemFontOfSize:14.0f];
    self.headerLabel = header;
    self.tableView.tableHeaderView = header;
    [self updateHeaderLabel];
}

- (void)configureNavigationItems {
    UIBarButtonItem *addItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(addDetailTapped:)];
    self.navigationItem.rightBarButtonItem = addItem;
}

#pragma mark - Actions

- (void)refreshTriggered:(id)sender {
    [self refreshDetailsForce:YES];
}

- (void)addDetailTapped:(id)sender {
    [self presentDetailFormWithDetail:nil];
}

#pragma mark - Data

- (void)refreshDetailsForce:(BOOL)force {
    if (!self.refreshControl.refreshing) {
        self.tableView.backgroundView = self.loadingIndicator;
        [self.loadingIndicator startAnimating];
    }
    __weak typeof(self) weakSelf = self;
    [self.repository fetchDetailsForFacture:self.facture forceRefresh:force completion:^(NSArray<WACDetailFacture *> *details, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        [strongSelf.loadingIndicator stopAnimating];
        if (strongSelf.refreshControl.refreshing) {
            [strongSelf.refreshControl endRefreshing];
        }
        if (details) {
            strongSelf.details = details;
            [strongSelf.tableView reloadData];
            [strongSelf updateHeaderLabel];
        }
        if (error && details.count == 0) {
            [strongSelf showError:NSLocalizedString(@"Chargement impossible", nil) message:error.localizedDescription];
        }
        [strongSelf updateBackgroundMessage];
    }];
}

- (void)updateHeaderLabel {
    NSDecimalNumber *total = [NSDecimalNumber zero];
    for (WACDetailFacture *detail in self.details) {
        if (detail.lineTotal) {
            total = [total decimalNumberByAdding:detail.lineTotal];
        }
    }
    NSString *clientName = [self.facture.client displayName];
    NSString *dateString = @"";
    if (self.facture.issueDate) {
        dateString = [[self.class invoiceDateFormatter] stringFromDate:self.facture.issueDate];
    }
    self.headerLabel.text = [NSString stringWithFormat:NSLocalizedString(@"Client : %@\nDate : %@\nTotal HT : %@", nil), clientName ?: @"-", dateString ?: @"-", total];
    self.facture = [[WACFacture alloc] initWithNumber:self.facture.number issueDate:self.facture.issueDate client:self.facture.client details:self.details totalHT:total];
}

- (void)updateBackgroundMessage {
    if (self.details.count == 0) {
        UILabel *label = [[UILabel alloc] init];
        label.textAlignment = NSTextAlignmentCenter;
        label.textColor = [UIColor darkGrayColor];
        label.text = NSLocalizedString(@"Aucune ligne", nil);
        self.tableView.backgroundView = label;
    } else {
        self.tableView.backgroundView = self.loadingIndicator;
    }
}

#pragma mark - Forms

- (void)presentDetailFormWithDetail:(WACDetailFacture *)detail {
    BOOL isNew = (detail == nil);
    NSString *title = isNew ? NSLocalizedString(@"Nouvelle ligne", nil) : NSLocalizedString(@"Modifier la ligne", nil);
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Référence produit", nil);
        textField.text = detail.product.reference;
        textField.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        textField.enabled = isNew;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Désignation", nil);
        textField.text = detail.product.designation;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Prix unitaire", nil);
        textField.keyboardType = UIKeyboardTypeDecimalPad;
        textField.text = detail.unitPrice.description;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Quantité", nil);
        textField.keyboardType = UIKeyboardTypeNumberPad;
        textField.text = detail.quantity > 0 ? [NSString stringWithFormat:@"%ld", (long)detail.quantity] : @"";
    }];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Annuler", nil) style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Enregistrer", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        UITextField *refField = alert.textFields[0];
        UITextField *designationField = alert.textFields[1];
        UITextField *priceField = alert.textFields[2];
        UITextField *quantityField = alert.textFields[3];

        NSString *reference = [refField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (reference.length == 0) {
            [strongSelf showError:NSLocalizedString(@"Référence manquante", nil) message:NSLocalizedString(@"La référence est requise.", nil)];
            return;
        }
        NSDecimalNumber *unitPrice = [NSDecimalNumber decimalNumberWithString:priceField.text];
        if ([unitPrice isEqualToNumber:[NSDecimalNumber notANumber]]) {
            unitPrice = [NSDecimalNumber zero];
        }
        NSInteger quantity = [quantityField.text integerValue];
        if (quantity <= 0) {
            quantity = 1;
        }
        NSDecimalNumber *qtyNumber = [NSDecimalNumber decimalNumberWithDecimal:[[NSNumber numberWithInteger:quantity] decimalValue]];
        NSDecimalNumber *lineTotal = [unitPrice decimalNumberByMultiplyingBy:qtyNumber];
        WACProduit *produit = [[WACProduit alloc] initWithReference:reference designation:designationField.text unitPrice:unitPrice];
        WACDetailFacture *payload = [[WACDetailFacture alloc] initWithProduct:produit quantity:quantity unitPrice:unitPrice lineTotal:lineTotal];
        [strongSelf saveDetail:payload isNew:isNew originalReference:detail.product.reference];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)saveDetail:(WACDetailFacture *)detail isNew:(BOOL)isNew originalReference:(NSString *)reference {
    __weak typeof(self) weakSelf = self;
    [self.repository saveDetail:detail forFacture:self.facture isNew:isNew completion:^(WACDetailFacture *result, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (error) {
            [strongSelf showError:NSLocalizedString(@"Echec", nil) message:error.localizedDescription];
        }
        [strongSelf refreshDetailsForce:YES];
    }];
}

- (void)deleteDetailAtIndexPath:(NSIndexPath *)indexPath {
    WACDetailFacture *detail = self.details[indexPath.row];
    __weak typeof(self) weakSelf = self;
    [self.repository deleteDetailWithReference:detail.product.reference forFacture:self.facture completion:^(BOOL success, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!success) {
            [strongSelf showError:NSLocalizedString(@"Echec", nil) message:error.localizedDescription];
        }
        [strongSelf refreshDetailsForce:YES];
    }];
}

#pragma mark - Table view

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.details.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"DetailCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
    }
    WACDetailFacture *detail = self.details[indexPath.row];
    cell.textLabel.text = detail.product.designation.length > 0 ? detail.product.designation : detail.product.reference;
    NSString *line = [NSString stringWithFormat:NSLocalizedString(@"Qté: %ld  PU: %@  Total: %@", nil), (long)detail.quantity, detail.unitPrice, detail.lineTotal];
    cell.detailTextLabel.text = line;
    return cell;
}

- (NSArray<UITableViewRowAction *> *)tableView:(UITableView *)tableView editActionsForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewRowAction *editAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleNormal title:NSLocalizedString(@"Modifier", nil) handler:^(UITableViewRowAction *action, NSIndexPath *indexPath) {
        WACDetailFacture *detail = self.details[indexPath.row];
        [self presentDetailFormWithDetail:detail];
    }];
    editAction.backgroundColor = [UIColor colorWithRed:0.20f green:0.60f blue:0.86f alpha:1.0f];

    UITableViewRowAction *deleteAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleDestructive title:NSLocalizedString(@"Supprimer", nil) handler:^(UITableViewRowAction *action, NSIndexPath *indexPath) {
        [self deleteDetailAtIndexPath:indexPath];
    }];
    return @[deleteAction, editAction];
}

#pragma mark - Helpers

- (void)showError:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"OK", nil) style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

+ (NSDateFormatter *)invoiceDateFormatter {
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
