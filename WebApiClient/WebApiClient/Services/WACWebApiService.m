#import \"WACWebApiService.h\"
#import \"WACAPIClient.h\"
#import \"WACClient.h\"
#import \"WACProduit.h\"
#import \"WACFacture.h\"
#import \"WACDetailFacture.h\"

@interface WACWebApiService ()
@property (nonatomic, strong) WACAPIClient *client;
@end

@implementation WACWebApiService

- (instancetype)init {
    return [self initWithClient:[[WACAPIClient alloc] init]];
}

- (instancetype)initWithClient:(WACAPIClient *)client {
    self = [super init];
    if (self) {
        _client = client ?: [[WACAPIClient alloc] init];
    }
    return self;
}

#pragma mark - Clients

- (void)listClients:(WACClientListCompletion)completion {
    [self.client GET:@\"api/clients\" parameters:nil completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self clientsFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)createClient:(WACClient *)client completion:(WACClientCompletion)completion {
    NSDictionary *body = [client dictionaryRepresentation];
    [self.client POST:@\"api/clients\" body:body completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self clientFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)updateClient:(WACClient *)client completion:(WACClientCompletion)completion {
    if (client.identifier.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-10 userInfo:@{NSLocalizedDescriptionKey: @\"Missing client identifier\"}];
            completion(nil, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/clients/%@\", [self urlEncode:client.identifier]];
    NSDictionary *body = [client dictionaryRepresentation];
    [self.client PUT:path body:body completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self clientFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)deleteClientWithIdentifier:(NSString *)identifier completion:(WACOperationCompletion)completion {
    if (identifier.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-11 userInfo:@{NSLocalizedDescriptionKey: @\"Missing client identifier\"}];
            completion(NO, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/clients/%@\", [self urlEncode:identifier]];
    [self.client DELETE:path completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error == nil, error);
        }
    }];
}

#pragma mark - Produits

- (void)listProduits:(WACProduitListCompletion)completion {
    [self.client GET:@\"api/produits\" parameters:nil completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self produitsFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)createProduit:(WACProduit *)produit completion:(WACProduitCompletion)completion {
    NSDictionary *body = [produit dictionaryRepresentation];
    [self.client POST:@\"api/produits\" body:body completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self produitFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)updateProduit:(WACProduit *)produit completion:(WACProduitCompletion)completion {
    if (produit.reference.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-20 userInfo:@{NSLocalizedDescriptionKey: @\"Missing product reference\"}];
            completion(nil, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/produits/%@\", [self urlEncode:produit.reference]];
    NSDictionary *body = [produit dictionaryRepresentation];
    [self.client PUT:path body:body completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self produitFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)deleteProduitWithReference:(NSString *)reference completion:(WACOperationCompletion)completion {
    if (reference.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-21 userInfo:@{NSLocalizedDescriptionKey: @\"Missing product reference\"}];
            completion(NO, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/produits/%@\", [self urlEncode:reference]];
    [self.client DELETE:path completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error == nil, error);
        }
    }];
}

#pragma mark - Factures

- (void)listFactures:(WACFactureListCompletion)completion {
    [self.client GET:@\"api/factures\" parameters:nil completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self facturesFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)getFactureWithNumber:(NSString *)number completion:(WACFactureCompletion)completion {
    if (number.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-30 userInfo:@{NSLocalizedDescriptionKey: @\"Missing invoice number\"}];
            completion(nil, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/factures/%@\", [self urlEncode:number]];
    [self.client GET:path parameters:nil completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self factureFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)createFacture:(WACFacture *)facture completion:(WACFactureCompletion)completion {
    NSDictionary *body = [facture dictionaryRepresentation];
    [self.client POST:@\"api/factures\" body:body completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self factureFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)updateFacture:(WACFacture *)facture completion:(WACFactureCompletion)completion {
    if (facture.number.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-31 userInfo:@{NSLocalizedDescriptionKey: @\"Missing invoice number\"}];
            completion(nil, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/factures/%@\", [self urlEncode:facture.number]];
    NSDictionary *body = [facture dictionaryRepresentation];
    [self.client PUT:path body:body completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self factureFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)deleteFactureWithNumber:(NSString *)number completion:(WACOperationCompletion)completion {
    if (number.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-32 userInfo:@{NSLocalizedDescriptionKey: @\"Missing invoice number\"}];
            completion(NO, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/factures/%@\", [self urlEncode:number]];
    [self.client DELETE:path completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error == nil, error);
        }
    }];
}

#pragma mark - Details

- (void)listDetailsForFacture:(NSString *)factureNumber completion:(WACDetailListCompletion)completion {
    if (factureNumber.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-40 userInfo:@{NSLocalizedDescriptionKey: @\"Missing invoice number\"}];
            completion(nil, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/factures/%@/details\", [self urlEncode:factureNumber]];
    [self.client GET:path parameters:nil completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self detailsFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)createDetail:(WACDetailFacture *)detail forFacture:(NSString *)factureNumber completion:(WACDetailCompletion)completion {
    if (factureNumber.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-41 userInfo:@{NSLocalizedDescriptionKey: @\"Missing invoice number\"}];
            completion(nil, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/factures/%@/details\", [self urlEncode:factureNumber]];
    NSDictionary *body = [detail dictionaryRepresentation];
    [self.client POST:path body:body completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self detailFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)updateDetail:(WACDetailFacture *)detail forFacture:(NSString *)factureNumber completion:(WACDetailCompletion)completion {
    if (factureNumber.length == 0 || detail.product.reference.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-42 userInfo:@{NSLocalizedDescriptionKey: @\"Missing identifiers\"}];
            completion(nil, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/factures/%@/details/%@\", [self urlEncode:factureNumber], [self urlEncode:detail.product.reference]];
    NSDictionary *body = [detail dictionaryRepresentation];
    [self.client PUT:path body:body completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error ? nil : [self detailFromJSONObject:jsonObject], error);
        }
    }];
}

- (void)deleteDetailForFacture:(NSString *)factureNumber reference:(NSString *)reference completion:(WACOperationCompletion)completion {
    if (factureNumber.length == 0 || reference.length == 0) {
        if (completion) {
            NSError *err = [NSError errorWithDomain:@\"WACWebApiService\" code:-43 userInfo:@{NSLocalizedDescriptionKey: @\"Missing identifiers\"}];
            completion(NO, err);
        }
        return;
    }
    NSString *path = [NSString stringWithFormat:@\"api/factures/%@/details/%@\", [self urlEncode:factureNumber], [self urlEncode:reference]];
    [self.client DELETE:path completion:^(id jsonObject, NSHTTPURLResponse *response, NSError *error) {
        if (completion) {
            completion(error == nil, error);
        }
    }];
}

#pragma mark - Helpers

- (NSArray<WACClient *> *)clientsFromJSONObject:(id)jsonObject {
    if (![jsonObject isKindOfClass:[NSArray class]]) {
        return @[];
    }
    NSMutableArray *result = [NSMutableArray array];
    for (id item in (NSArray *)jsonObject) {
        WACClient *client = [self clientFromJSONObject:item];
        if (client) {
            [result addObject:client];
        }
    }
    return result;
}

- (WACClient *)clientFromJSONObject:(id)jsonObject {
    if (![jsonObject isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    return [[WACClient alloc] initWithDictionary:jsonObject];
}

- (NSArray<WACProduit *> *)produitsFromJSONObject:(id)jsonObject {
    if (![jsonObject isKindOfClass:[NSArray class]]) {
        return @[];
    }
    NSMutableArray *result = [NSMutableArray array];
    for (id item in (NSArray *)jsonObject) {
        WACProduit *produit = [self produitFromJSONObject:item];
        if (produit) {
            [result addObject:produit];
        }
    }
    return result;
}

- (WACProduit *)produitFromJSONObject:(id)jsonObject {
    if (![jsonObject isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    return [[WACProduit alloc] initWithDictionary:jsonObject];
}

- (NSArray<WACFacture *> *)facturesFromJSONObject:(id)jsonObject {
    if (![jsonObject isKindOfClass:[NSArray class]]) {
        return @[];
    }
    NSMutableArray *result = [NSMutableArray array];
    for (id item in (NSArray *)jsonObject) {
        WACFacture *facture = [self factureFromJSONObject:item];
        if (facture) {
            [result addObject:facture];
        }
    }
    return result;
}

- (WACFacture *)factureFromJSONObject:(id)jsonObject {
    if (![jsonObject isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    return [[WACFacture alloc] initWithDictionary:jsonObject];
}

- (NSArray<WACDetailFacture *> *)detailsFromJSONObject:(id)jsonObject {
    if (![jsonObject isKindOfClass:[NSArray class]]) {
        return @[];
    }
    NSMutableArray *result = [NSMutableArray array];
    for (id item in (NSArray *)jsonObject) {
        WACDetailFacture *detail = [self detailFromJSONObject:item];
        if (detail) {
            [result addObject:detail];
        }
    }
    return result;
}

- (WACDetailFacture *)detailFromJSONObject:(id)jsonObject {
    if (![jsonObject isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    return [[WACDetailFacture alloc] initWithDictionary:jsonObject];
}

- (NSString *)urlEncode:(NSString *)value {
    if (!value) {
        return @\"\"; 
    }
    static NSCharacterSet *allowed = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSMutableCharacterSet *set = [[NSCharacterSet URLPathAllowedCharacterSet] mutableCopy];
        [set removeCharactersInString:@\"/?&%\"];
        allowed = [set copy];
    });
    return [value stringByAddingPercentEncodingWithAllowedCharacters:allowed];
}

@end
