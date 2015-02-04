#import <Foundation/Foundation.h>

typedef void (^WACAPIClientCompletion)(id jsonObject, NSHTTPURLResponse *response, NSError *error);

@interface WACAPIClient : NSObject

- (instancetype)initWithSession:(NSURLSession *)session;

- (void)GET:(NSString *)path
 parameters:(NSDictionary *)parameters
 completion:(WACAPIClientCompletion)completion;

- (void)POST:(NSString *)path
        body:(id)body
 completion:(WACAPIClientCompletion)completion;

- (void)PUT:(NSString *)path
       body:(id)body
 completion:(WACAPIClientCompletion)completion;

- (void)DELETE:(NSString *)path
      completion:(WACAPIClientCompletion)completion;

@end
