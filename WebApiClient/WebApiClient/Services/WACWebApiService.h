#import <Foundation/Foundation.h>

@class WACAPIClient;
@class WACClient;
@class WACProduit;
@class WACFacture;
@class WACDetailFacture;

typedef void (^WACClientListCompletion)(NSArray<WACClient *> *clients, NSError *error);
typedef void (^WACClientCompletion)(WACClient *client, NSError *error);
typedef void (^WACProduitListCompletion)(NSArray<WACProduit *> *produits, NSError *error);
typedef void (^WACProduitCompletion)(WACProduit *produit, NSError *error);
typedef void (^WACFactureListCompletion)(NSArray<WACFacture *> *factures, NSError *error);
typedef void (^WACFactureCompletion)(WACFacture *facture, NSError *error);
typedef void (^WACDetailListCompletion)(NSArray<WACDetailFacture *> *details, NSError *error);
typedef void (^WACDetailCompletion)(WACDetailFacture *detail, NSError *error);
typedef void (^WACOperationCompletion)(BOOL success, NSError *error);

@interface WACWebApiService : NSObject

- (instancetype)initWithClient:(WACAPIClient *)client;

- (void)listClients:(WACClientListCompletion)completion;
- (void)createClient:(WACClient *)client completion:(WACClientCompletion)completion;
- (void)updateClient:(WACClient *)client completion:(WACClientCompletion)completion;
- (void)deleteClientWithIdentifier:(NSString *)identifier completion:(WACOperationCompletion)completion;

- (void)listProduits:(WACProduitListCompletion)completion;
- (void)createProduit:(WACProduit *)produit completion:(WACProduitCompletion)completion;
- (void)updateProduit:(WACProduit *)produit completion:(WACProduitCompletion)completion;
- (void)deleteProduitWithReference:(NSString *)reference completion:(WACOperationCompletion)completion;

- (void)listFactures:(WACFactureListCompletion)completion;
- (void)getFactureWithNumber:(NSString *)number completion:(WACFactureCompletion)completion;
- (void)createFacture:(WACFacture *)facture completion:(WACFactureCompletion)completion;
- (void)updateFacture:(WACFacture *)facture completion:(WACFactureCompletion)completion;
- (void)deleteFactureWithNumber:(NSString *)number completion:(WACOperationCompletion)completion;

- (void)listDetailsForFacture:(NSString *)factureNumber completion:(WACDetailListCompletion)completion;
- (void)createDetail:(WACDetailFacture *)detail forFacture:(NSString *)factureNumber completion:(WACDetailCompletion)completion;
- (void)updateDetail:(WACDetailFacture *)detail forFacture:(NSString *)factureNumber completion:(WACDetailCompletion)completion;
- (void)deleteDetailForFacture:(NSString *)factureNumber reference:(NSString *)reference completion:(WACOperationCompletion)completion;

@end
