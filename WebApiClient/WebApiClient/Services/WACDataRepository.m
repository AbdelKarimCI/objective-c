#import \"WACDataRepository.h\"
#import \"WACWebApiService.h\"
#import \"WACLocalCacheStore.h\"
#import \"WACClient.h\"
#import \"WACProduit.h\"
#import \"WACFacture.h\"
#import \"WACDetailFacture.h\"
#import \"WACWidgetBridge.h\"

static NSString * const kCacheClientsKey = @\"clients\";
static NSString * const kCacheProduitsKey = @\"produits\";
static NSString * const kCacheFacturesKey = @\"factures\";

@interface WACDataRepository ()
@property (nonatomic, strong) WACWebApiService *service;
@property (nonatomic, strong) dispatch_queue_t cacheQueue;
@end

@implementation WACDataRepository

- (instancetype)init {
    return [self initWithService:[[WACWebApiService alloc] init]];
}

- (instancetype)initWithService:(WACWebApiService *)service {
    self = [super init];
    if (self) {
        _service = service ?: [[WACWebApiService alloc] init];
        _cacheQueue = dispatch_queue_create("com.example.webapiclient.repository", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

#pragma mark - Clients

- (void)fetchClientsWithForceRefresh:(BOOL)force completion:(WACRepositoryClientsCompletion)completion {
    [self.service listClients:^(NSArray<WACClient *> *clients, NSError *error) {
        if (!error && clients) {
            [self cacheClients:clients];
            [self deliverOnMainQueueClients:clients error:nil completion:completion];
            return;
        }
        if (!force) {
            NSArray<WACClient *> *cached = [self cachedClients];
            if (cached.count > 0) {
                [self deliverOnMainQueueClients:cached error:nil completion:completion];
                return;
            }
        }
        [self deliverOnMainQueueClients:nil error:error completion:completion];
    }];
}

- (void)saveClient:(WACClient *)client isNew:(BOOL)isNew completion:(WACRepositoryClientCompletion)completion {
    WACClientCompletion handler = ^(WACClient *result, NSError *error) {
        if (!error && result) {
            [self refreshClientsCacheWithUpdatedClient:result removing:(!isNew ? client : nil)];
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(result, error);
            });
        }
    };
    if (isNew) {
        [self.service createClient:client completion:handler];
    } else {
        [self.service updateClient:client completion:handler];
    }
}

- (void)deleteClient:(WACClient *)client completion:(WACRepositoryOperationCompletion)completion {
    [self.service deleteClientWithIdentifier:client.identifier completion:^(BOOL success, NSError *error) {
        if (success) {
            [self removeClientFromCache:client];
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(success, error);
            });
        }
    }];
}

#pragma mark - Produits

- (void)fetchProduitsWithForceRefresh:(BOOL)force completion:(WACRepositoryProduitsCompletion)completion {
    [self.service listProduits:^(NSArray<WACProduit *> *produits, NSError *error) {
        if (!error && produits) {
            [self cacheProduits:produits];
            [self deliverOnMainQueueProduits:produits error:nil completion:completion];
            return;
        }
        if (!force) {
            NSArray<WACProduit *> *cached = [self cachedProduits];
            if (cached.count > 0) {
                [self deliverOnMainQueueProduits:cached error:nil completion:completion];
                return;
            }
        }
        [self deliverOnMainQueueProduits:nil error:error completion:completion];
    }];
}

- (void)saveProduit:(WACProduit *)produit isNew:(BOOL)isNew completion:(WACRepositoryProduitCompletion)completion {
    WACProduitCompletion handler = ^(WACProduit *result, NSError *error) {
        if (!error && result) {
            [self refreshProduitsCacheWithProduit:result replacingReference:(!isNew ? produit.reference : nil)];
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(result, error);
            });
        }
    };
    if (isNew) {
        [self.service createProduit:produit completion:handler];
    } else {
        [self.service updateProduit:produit completion:handler];
    }
}

- (void)deleteProduit:(WACProduit *)produit completion:(WACRepositoryOperationCompletion)completion {
    [self.service deleteProduitWithReference:produit.reference completion:^(BOOL success, NSError *error) {
        if (success) {
            [self removeProduitFromCache:produit];
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(success, error);
            });
        }
    }];
}

#pragma mark - Factures

- (void)fetchFacturesWithForceRefresh:(BOOL)force completion:(WACRepositoryFacturesCompletion)completion {
    [self.service listFactures:^(NSArray<WACFacture *> *factures, NSError *error) {
        if (!error && factures) {
            [self cacheFactures:factures];
            [self deliverOnMainQueueFactures:factures error:nil completion:completion];
            return;
        }
        if (!force) {
            NSArray<WACFacture *> *cached = [self cachedFactures];
            if (cached.count > 0) {
                [self deliverOnMainQueueFactures:cached error:nil completion:completion];
                return;
            }
        }
        [self deliverOnMainQueueFactures:nil error:error completion:completion];
    }];
}

- (void)fetchFacturesForClientIdentifier:(NSString *)identifier forceRefresh:(BOOL)force completion:(WACRepositoryFacturesCompletion)completion {
    [self fetchFacturesWithForceRefresh:force completion:^(NSArray<WACFacture *> *factures, NSError *error) {
        NSArray<WACFacture *> *filtered = factures;
        if (identifier.length > 0) {
            NSMutableArray *results = [NSMutableArray array];
            for (WACFacture *facture in factures) {
                if ([facture.client.identifier isEqualToString:identifier]) {
                    [results addObject:facture];
                }
            }
            filtered = results;
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(filtered, error);
            });
        }
    }];
}

- (void)saveFacture:(WACFacture *)facture isNew:(BOOL)isNew completion:(WACRepositoryFactureCompletion)completion {
    WACFactureCompletion handler = ^(WACFacture *result, NSError *error) {
        if (!error && result) {
            [self refreshFacturesCacheWithFacture:result removingNumber:(!isNew ? facture.number : nil)];
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(result, error);
            });
        }
    };
    if (isNew) {
        [self.service createFacture:facture completion:handler];
    } else {
        [self.service updateFacture:facture completion:handler];
    }
}

- (void)deleteFacture:(WACFacture *)facture completion:(WACRepositoryOperationCompletion)completion {
    [self.service deleteFactureWithNumber:facture.number completion:^(BOOL success, NSError *error) {
        if (success) {
            [self removeFactureFromCache:facture];
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(success, error);
            });
        }
    }];
}

#pragma mark - Details

- (void)fetchDetailsForFacture:(WACFacture *)facture forceRefresh:(BOOL)force completion:(WACRepositoryDetailsCompletion)completion {
    if (facture.number.length == 0) {
        if (completion) {
            NSError *error = [NSError errorWithDomain:@\"WACDataRepository\" code:-50 userInfo:@{NSLocalizedDescriptionKey: @\"Missing invoice number\"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(nil, error);
            });
        }
        return;
    }
    [self.service listDetailsForFacture:facture.number completion:^(NSArray<WACDetailFacture *> *details, NSError *error) {
        if (!error && details) {
            [self cacheDetails:details forFactureNumber:facture.number];
            [self deliverOnMainQueueDetails:details error:nil completion:completion];
            return;
        }
        if (!force) {
            NSArray<WACDetailFacture *> *cached = [self cachedDetailsForFactureNumber:facture.number];
            if (cached.count > 0) {
                [self deliverOnMainQueueDetails:cached error:nil completion:completion];
                return;
            }
        }
        [self deliverOnMainQueueDetails:nil error:error completion:completion];
    }];
}

- (void)saveDetail:(WACDetailFacture *)detail forFacture:(WACFacture *)facture isNew:(BOOL)isNew completion:(WACRepositoryDetailCompletion)completion {
    if (facture.number.length == 0) {
        if (completion) {
            NSError *error = [NSError errorWithDomain:@\"WACDataRepository\" code:-51 userInfo:@{NSLocalizedDescriptionKey: @\"Missing invoice number\"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(nil, error);
            });
        }
        return;
    }
    WACDetailCompletion handler = ^(WACDetailFacture *result, NSError *error) {
        if (!error && result) {
            [self refreshDetailsCacheForFacture:facture.number withDetail:result removingReference:(!isNew ? detail.product.reference : nil)];
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(result, error);
            });
        }
    };
    if (isNew) {
        [self.service createDetail:detail forFacture:facture.number completion:handler];
    } else {
        [self.service updateDetail:detail forFacture:facture.number completion:handler];
    }
}

- (void)deleteDetailWithReference:(NSString *)reference forFacture:(WACFacture *)facture completion:(WACRepositoryOperationCompletion)completion {
    if (facture.number.length == 0 || reference.length == 0) {
        if (completion) {
            NSError *error = [NSError errorWithDomain:@\"WACDataRepository\" code:-52 userInfo:@{NSLocalizedDescriptionKey: @\"Missing identifiers\"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(NO, error);
            });
        }
        return;
    }
    [self.service deleteDetailForFacture:facture.number reference:reference completion:^(BOOL success, NSError *error) {
        if (success) {
            [self removeDetailFromCacheForFacture:facture.number reference:reference];
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(success, error);
            });
        }
    }];
}

#pragma mark - Cache helpers

- (void)cacheClients:(NSArray<WACClient *> *)clients {
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:clients.count];
        for (WACClient *client in clients) {
            [array addObject:[client dictionaryRepresentation]];
        }
        [WACLocalCacheStore saveJSONArray:array forKey:kCacheClientsKey];
    });
}

- (NSArray<WACClient *> *)cachedClients {
    NSArray *json = [WACLocalCacheStore loadJSONArrayForKey:kCacheClientsKey];
    NSMutableArray *clients = [NSMutableArray array];
    for (NSDictionary *item in json) {
        if ([item isKindOfClass:[NSDictionary class]]) {
            [clients addObject:[[WACClient alloc] initWithDictionary:item]];
        }
    }
    return clients;
}

- (void)refreshClientsCacheWithUpdatedClient:(WACClient *)client removing:(WACClient *)removed {
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *json = [[WACLocalCacheStore loadJSONArrayForKey:kCacheClientsKey] mutableCopy];
        if (!json) {
            json = [NSMutableArray array];
        }
        NSString *identifierToRemove = removed.identifier.length > 0 ? removed.identifier : client.identifier;
        if (identifierToRemove.length > 0) {
            NSIndexSet *indexes = [json indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
                if (![obj isKindOfClass:[NSDictionary class]]) {
                    return NO;
                }
                NSString *value = [obj objectForKey:@\"Identifiant\"];
                return [value isEqualToString:identifierToRemove];
            }];
            if (indexes.count > 0) {
                [json removeObjectsAtIndexes:indexes];
            }
        }
        [json addObject:[client dictionaryRepresentation]];
        [WACLocalCacheStore saveJSONArray:json forKey:kCacheClientsKey];
    });
}

- (void)removeClientFromCache:(WACClient *)client {
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *json = [[WACLocalCacheStore loadJSONArrayForKey:kCacheClientsKey] mutableCopy];
        if (!json) {
            return;
        }
        NSIndexSet *indexes = [json indexesOfObjectsPassingTest:^BOOL(NSDictionary *obj, NSUInteger idx, BOOL *stop) {
            return [[obj objectForKey:@\"Identifiant\"] isEqualToString:client.identifier];
        }];
        if (indexes.count > 0) {
            [json removeObjectsAtIndexes:indexes];
            [WACLocalCacheStore saveJSONArray:json forKey:kCacheClientsKey];
        }
    });
}

- (void)cacheProduits:(NSArray<WACProduit *> *)produits {
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:produits.count];
        for (WACProduit *produit in produits) {
            [array addObject:[produit dictionaryRepresentation]];
        }
        [WACLocalCacheStore saveJSONArray:array forKey:kCacheProduitsKey];
    });
}

- (NSArray<WACProduit *> *)cachedProduits {
    NSArray *json = [WACLocalCacheStore loadJSONArrayForKey:kCacheProduitsKey];
    NSMutableArray *produits = [NSMutableArray array];
    for (NSDictionary *item in json) {
        if ([item isKindOfClass:[NSDictionary class]]) {
            [produits addObject:[[WACProduit alloc] initWithDictionary:item]];
        }
    }
    return produits;
}

- (void)refreshProduitsCacheWithProduit:(WACProduit *)produit replacingReference:(NSString *)reference {
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *json = [[WACLocalCacheStore loadJSONArrayForKey:kCacheProduitsKey] mutableCopy];
        if (!json) {
            json = [NSMutableArray array];
        }
        NSString *referenceToRemove = reference.length > 0 ? reference : produit.reference;
        if (referenceToRemove.length > 0) {
            NSIndexSet *indexes = [json indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
                if (![obj isKindOfClass:[NSDictionary class]]) {
                    return NO;
                }
                NSString *value = [obj objectForKey:@\"Reference\"];
                return [value isEqualToString:referenceToRemove];
            }];
            if (indexes.count > 0) {
                [json removeObjectsAtIndexes:indexes];
            }
        }
        [json addObject:[produit dictionaryRepresentation]];
        [WACLocalCacheStore saveJSONArray:json forKey:kCacheProduitsKey];
    });
}

- (void)removeProduitFromCache:(WACProduit *)produit {
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *json = [[WACLocalCacheStore loadJSONArrayForKey:kCacheProduitsKey] mutableCopy];
        if (!json) {
            return;
        }
        NSIndexSet *indexes = [json indexesOfObjectsPassingTest:^BOOL(NSDictionary *obj, NSUInteger idx, BOOL *stop) {
            return [[obj objectForKey:@\"Reference\"] isEqualToString:produit.reference];
        }];
        if (indexes.count > 0) {
            [json removeObjectsAtIndexes:indexes];
            [WACLocalCacheStore saveJSONArray:json forKey:kCacheProduitsKey];
        }
    });
}

- (void)cacheFactures:(NSArray<WACFacture *> *)factures {
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:factures.count];
        for (WACFacture *facture in factures) {
            [array addObject:[facture dictionaryRepresentation]];
        }
        [WACLocalCacheStore saveJSONArray:array forKey:kCacheFacturesKey];
        [self scheduleWidgetRefresh];
    });
}

- (NSArray<WACFacture *> *)cachedFactures {
    NSArray *json = [WACLocalCacheStore loadJSONArrayForKey:kCacheFacturesKey];
    NSMutableArray *factures = [NSMutableArray array];
    for (NSDictionary *item in json) {
        if ([item isKindOfClass:[NSDictionary class]]) {
            [factures addObject:[[WACFacture alloc] initWithDictionary:item]];
        }
    }
    return factures;
}

- (void)refreshFacturesCacheWithFacture:(WACFacture *)facture removingNumber:(NSString *)number {
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *json = [[WACLocalCacheStore loadJSONArrayForKey:kCacheFacturesKey] mutableCopy];
        if (!json) {
            json = [NSMutableArray array];
        }
        NSString *numberToRemove = number.length > 0 ? number : facture.number;
        if (numberToRemove.length > 0) {
            NSIndexSet *indexes = [json indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
                if (![obj isKindOfClass:[NSDictionary class]]) {
                    return NO;
                }
                NSString *value = [obj objectForKey:@\"Numero\"];
                return [value isEqualToString:numberToRemove];
            }];
            if (indexes.count > 0) {
                [json removeObjectsAtIndexes:indexes];
            }
        }
        [json addObject:[facture dictionaryRepresentation]];
        [WACLocalCacheStore saveJSONArray:json forKey:kCacheFacturesKey];
        [self scheduleWidgetRefresh];
    });
}

- (void)removeFactureFromCache:(WACFacture *)facture {
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *json = [[WACLocalCacheStore loadJSONArrayForKey:kCacheFacturesKey] mutableCopy];
        if (!json) {
            return;
        }
        NSIndexSet *indexes = [json indexesOfObjectsPassingTest:^BOOL(NSDictionary *obj, NSUInteger idx, BOOL *stop) {
            return [[obj objectForKey:@\"Numero\"] isEqualToString:facture.number];
        }];
        if (indexes.count > 0) {
            [json removeObjectsAtIndexes:indexes];
            [WACLocalCacheStore saveJSONArray:json forKey:kCacheFacturesKey];
            [self scheduleWidgetRefresh];
        }
    });
}

- (void)cacheDetails:(NSArray<WACDetailFacture *> *)details forFactureNumber:(NSString *)number {
    if (number.length == 0) {
        return;
    }
    dispatch_async(self.cacheQueue, ^{
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:details.count];
        for (WACDetailFacture *detail in details) {
            [array addObject:[detail dictionaryRepresentation]];
        }
        [WACLocalCacheStore saveJSONArray:array forKey:[self cacheKeyForDetails:number]];
        [self scheduleWidgetRefresh];
    });
}

- (NSArray<WACDetailFacture *> *)cachedDetailsForFactureNumber:(NSString *)number {
    NSArray *json = [WACLocalCacheStore loadJSONArrayForKey:[self cacheKeyForDetails:number]];
    NSMutableArray *details = [NSMutableArray array];
    for (NSDictionary *item in json) {
        if ([item isKindOfClass:[NSDictionary class]]) {
            [details addObject:[[WACDetailFacture alloc] initWithDictionary:item]];
        }
    }
    return details;
}

- (void)refreshDetailsCacheForFacture:(NSString *)number withDetail:(WACDetailFacture *)detail removingReference:(NSString *)reference {
    if (number.length == 0) {
        return;
    }
    dispatch_async(self.cacheQueue, ^{
        NSString *key = [self cacheKeyForDetails:number];
        NSMutableArray *json = [[WACLocalCacheStore loadJSONArrayForKey:key] mutableCopy];
        if (!json) {
            json = [NSMutableArray array];
        }
        NSString *referenceToRemove = reference.length > 0 ? reference : detail.product.reference;
        if (referenceToRemove.length > 0) {
            NSIndexSet *indexes = [json indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
                if (![obj isKindOfClass:[NSDictionary class]]) {
                    return NO;
                }
                NSDictionary *product = [obj objectForKey:@\"Produit\"];
                if (![product isKindOfClass:[NSDictionary class]]) {
                    return NO;
                }
                NSString *value = [product objectForKey:@\"Reference\"];
                return [value isEqualToString:referenceToRemove];
            }];
            if (indexes.count > 0) {
                [json removeObjectsAtIndexes:indexes];
            }
        }
        [json addObject:[detail dictionaryRepresentation]];
        [WACLocalCacheStore saveJSONArray:json forKey:key];
        [self scheduleWidgetRefresh];
    });
}

- (void)removeDetailFromCacheForFacture:(NSString *)number reference:(NSString *)reference {
    if (number.length == 0 || reference.length == 0) {
        return;
    }
    dispatch_async(self.cacheQueue, ^{
        NSString *key = [self cacheKeyForDetails:number];
        NSMutableArray *json = [[WACLocalCacheStore loadJSONArrayForKey:key] mutableCopy];
        if (!json) {
            return;
        }
        NSIndexSet *indexes = [json indexesOfObjectsPassingTest:^BOOL(NSDictionary *obj, NSUInteger idx, BOOL *stop) {
            NSDictionary *product = obj[@\"Produit\"];
            return [product isKindOfClass:[NSDictionary class]] && [[product objectForKey:@\"Reference\"] isEqualToString:reference];
        }];
        if (indexes.count > 0) {
            [json removeObjectsAtIndexes:indexes];
            [WACLocalCacheStore saveJSONArray:json forKey:key];
            [self scheduleWidgetRefresh];
        }
    });
}

- (NSString *)cacheKeyForDetails:(NSString *)number {
    return [NSString stringWithFormat:@"details_%@", number ?: @""];
}

- (void)scheduleWidgetRefresh {
    __weak typeof(self) weakSelf = self;
    dispatch_async(self.cacheQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) {
            return;
        }
        NSArray<WACFacture *> *factures = [strongSelf cachedFactures];
        dispatch_async(dispatch_get_main_queue(), ^{
            [WACWidgetBridge storeFacturesSnapshot:factures];
        });
    });
}

#pragma mark - Completion helpers

- (void)deliverOnMainQueueClients:(NSArray<WACClient *> *)clients error:(NSError *)error completion:(WACRepositoryClientsCompletion)completion {
    if (!completion) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(clients, error);
    });
}

- (void)deliverOnMainQueueProduits:(NSArray<WACProduit *> *)produits error:(NSError *)error completion:(WACRepositoryProduitsCompletion)completion {
    if (!completion) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(produits, error);
    });
}

- (void)deliverOnMainQueueFactures:(NSArray<WACFacture *> *)factures error:(NSError *)error completion:(WACRepositoryFacturesCompletion)completion {
    if (!completion) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(factures, error);
    });
}

- (void)deliverOnMainQueueDetails:(NSArray<WACDetailFacture *> *)details error:(NSError *)error completion:(WACRepositoryDetailsCompletion)completion {
    if (!completion) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(details, error);
    });
}

@end



