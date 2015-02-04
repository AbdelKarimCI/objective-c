#import \"ProduitsViewController.h\"
#import \"WACDataRepository.h\"
#import \"WACAuthManager.h\"
#import \"WACProduit.h\"

@interface ProduitsViewController ()
@property (nonatomic, strong) WACDataRepository *repository;
@property (nonatomic, strong) WACAuthManager *authManager;
@property (nonatomic, copy) NSArray<WACProduit *> *produits;
@property (nonatomic, strong) UIActivityIndicatorView *loadingIndicator;
@end

@implementation ProduitsViewController

- (instancetype)initWithRepository:(WACDataRepository *)repository authManager:(WACAuthManager *)authManager {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _repository = repository;
        _authManager = authManager;
        _produits = @[];
        self.title = NSLocalizedString(@"Produits", nil);
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSAssert(NO, @"ProduitsViewController must be created programmatically");
    return [self initWithRepository:nil authManager:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configureTableView];
    [self configureNavigationItems];
    [self reloadProduitsForce:NO];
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

    UIBarButtonItem *addItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(addProduitTapped:)];
    self.navigationItem.rightBarButtonItem = addItem;
}

#pragma mark - Actions

- (void)refreshTriggered:(id)sender {
    [self reloadProduitsForce:YES];
}

- (void)logoutTapped:(id)sender {
    if (self.logoutHandler) {
        self.logoutHandler();
    }
}

- (void)addProduitTapped:(id)sender {
    [self presentProduitFormWithProduit:nil];
}

#pragma mark - Data

- (void)reloadProduitsForce:(BOOL)force {
    if (!self.refreshControl.refreshing) {
        self.tableView.backgroundView = self.loadingIndicator;
        [self.loadingIndicator startAnimating];
    }
    __weak typeof(self) weakSelf = self;
    [self.repository fetchProduitsWithForceRefresh:force completion:^(NSArray<WACProduit *> *produits, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        [strongSelf.loadingIndicator stopAnimating];
        if (strongSelf.refreshControl.refreshing) {
            [strongSelf.refreshControl endRefreshing];
        }
        if (produits) {
            strongSelf.produits = [produits sortedArrayUsingComparator:^NSComparisonResult(WACProduit *a, WACProduit *b) {
                return [a.reference localizedCaseInsensitiveCompare:b.reference];
            }];
            [strongSelf.tableView reloadData];
        }
        if (error && produits.count == 0) {
            [strongSelf showError:NSLocalizedString(@"Chargement impossible", nil) message:error.localizedDescription];
        }
        [strongSelf updateBackgroundMessage];
    }];
}

- (void)updateBackgroundMessage {
    if (self.produits.count == 0) {
        UILabel *label = [[UILabel alloc] init];
        label.textAlignment = NSTextAlignmentCenter;
        label.textColor = [UIColor darkGrayColor];
        label.text = NSLocalizedString(@"Aucun produit", nil);
        self.tableView.backgroundView = label;
    } else {
        self.tableView.backgroundView = self.loadingIndicator;
    }
}

#pragma mark - Forms

- (void)presentProduitFormWithProduit:(WACProduit *)produit {
    BOOL isNew = (produit == nil);
    NSString *title = isNew ? NSLocalizedString(@"Nouveau produit", nil) : NSLocalizedString(@"Modifier le produit", nil);
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Référence", nil);
        textField.text = produit.reference;
        textField.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        textField.enabled = isNew;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Désignation", nil);
        textField.text = produit.designation;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = NSLocalizedString(@"Prix unitaire", nil);
        textField.keyboardType = UIKeyboardTypeDecimalPad;
        textField.text = produit.unitPrice.description;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Annuler", nil) style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Enregistrer", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        UITextField *refField = alert.textFields[0];
        UITextField *designationField = alert.textFields[1];
        UITextField *priceField = alert.textFields[2];
        NSString *reference = [refField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (reference.length == 0) {
            [strongSelf showError:NSLocalizedString(@"Référence manquante", nil) message:NSLocalizedString(@"La référence est requise.", nil)];
            return;
        }
        NSDecimalNumber *price = [NSDecimalNumber decimalNumberWithString:priceField.text];
        if ([price isEqualToNumber:[NSDecimalNumber notANumber]]) {
            price = [NSDecimalNumber zero];
        }
        WACProduit *payload = [[WACProduit alloc] initWithReference:reference designation:designationField.text unitPrice:price];
        [strongSelf saveProduit:payload isNew:isNew];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)saveProduit:(WACProduit *)produit isNew:(BOOL)isNew {
    __weak typeof(self) weakSelf = self;
    [self.repository saveProduit:produit isNew:isNew completion:^(WACProduit *result, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (error) {
            [strongSelf showError:NSLocalizedString(@"Echec", nil) message:error.localizedDescription];
        }
        [strongSelf reloadProduitsForce:YES];
    }];
}

- (void)deleteProduitAtIndexPath:(NSIndexPath *)indexPath {
    WACProduit *produit = self.produits[indexPath.row];
    __weak typeof(self) weakSelf = self;
    [self.repository deleteProduit:produit completion:^(BOOL success, NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!success) {
            [strongSelf showError:NSLocalizedString(@"Echec", nil) message:error.localizedDescription];
        }
        [strongSelf reloadProduitsForce:YES];
    }];
}

#pragma mark - Table view

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.produits.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"ProduitCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
    }
    WACProduit *produit = self.produits[indexPath.row];
    cell.textLabel.text = produit.designation.length > 0 ? produit.designation : produit.reference;
    cell.detailTextLabel.text = [NSString stringWithFormat:NSLocalizedString(@"Ref: %@  Prix: %@", nil), produit.reference, produit.unitPrice];
    return cell;
}

- (NSArray<UITableViewRowAction *> *)tableView:(UITableView *)tableView editActionsForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewRowAction *editAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleNormal title:NSLocalizedString(@"Modifier", nil) handler:^(UITableViewRowAction *action, NSIndexPath *indexPath) {
        WACProduit *produit = self.produits[indexPath.row];
        [self presentProduitFormWithProduit:produit];
    }];
    editAction.backgroundColor = [UIColor colorWithRed:0.20f green:0.60f blue:0.86f alpha:1.0f];

    UITableViewRowAction *deleteAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleDestructive title:NSLocalizedString(@"Supprimer", nil) handler:^(UITableViewRowAction *action, NSIndexPath *indexPath) {
        [self deleteProduitAtIndexPath:indexPath];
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
