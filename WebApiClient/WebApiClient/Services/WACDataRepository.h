#import <Foundation/Foundation.h>

@class WACWebApiService;
@class WACClient;
@class WACProduit;
@class WACFacture;
@class WACDetailFacture;

typedef void (^WACRepositoryClientsCompletion)(NSArray<WACClient *> *clients, NSError *error);
typedef void (^WACRepositoryClientCompletion)(WACClient *client, NSError *error);
typedef void (^WACRepositoryProduitsCompletion)(NSArray<WACProduit *> *produits, NSError *error);
typedef void (^WACRepositoryProduitCompletion)(WACProduit *produit, NSError *error);
typedef void (^WACRepositoryFacturesCompletion)(NSArray<WACFacture *> *factures, NSError *error);
typedef void (^WACRepositoryFactureCompletion)(WACFacture *facture, NSError *error);
typedef void (^WACRepositoryDetailsCompletion)(NSArray<WACDetailFacture *> *details, NSError *error);
typedef void (^WACRepositoryDetailCompletion)(WACDetailFacture *detail, NSError *error);
typedef void (^WACRepositoryOperationCompletion)(BOOL success, NSError *error);

@interface WACDataRepository : NSObject

- (instancetype)initWithService:(WACWebApiService *)service;

- (void)fetchClientsWithForceRefresh:(BOOL)force completion:(WACRepositoryClientsCompletion)completion;
- (void)saveClient:(WACClient *)client isNew:(BOOL)isNew completion:(WACRepositoryClientCompletion)completion;
- (void)deleteClient:(WACClient *)client completion:(WACRepositoryOperationCompletion)completion;

- (void)fetchProduitsWithForceRefresh:(BOOL)force completion:(WACRepositoryProduitsCompletion)completion;
- (void)saveProduit:(WACProduit *)produit isNew:(BOOL)isNew completion:(WACRepositoryProduitCompletion)completion;
- (void)deleteProduit:(WACProduit *)produit completion:(WACRepositoryOperationCompletion)completion;

- (void)fetchFacturesWithForceRefresh:(BOOL)force completion:(WACRepositoryFacturesCompletion)completion;
- (void)fetchFacturesForClientIdentifier:(NSString *)identifier forceRefresh:(BOOL)force completion:(WACRepositoryFacturesCompletion)completion;
- (void)saveFacture:(WACFacture *)facture isNew:(BOOL)isNew completion:(WACRepositoryFactureCompletion)completion;
- (void)deleteFacture:(WACFacture *)facture completion:(WACRepositoryOperationCompletion)completion;

- (void)fetchDetailsForFacture:(WACFacture *)facture forceRefresh:(BOOL)force completion:(WACRepositoryDetailsCompletion)completion;
- (void)saveDetail:(WACDetailFacture *)detail forFacture:(WACFacture *)facture isNew:(BOOL)isNew completion:(WACRepositoryDetailCompletion)completion;
- (void)deleteDetailWithReference:(NSString *)reference forFacture:(WACFacture *)facture completion:(WACRepositoryOperationCompletion)completion;

@end
