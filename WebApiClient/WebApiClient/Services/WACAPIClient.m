#import \"WACAPIClient.h\"
#import \"WACApiConfigStore.h\"
#import \"WACTokenStore.h\"
#import \"WACSessionEvents.h\"

static NSString * const WACAPIClientErrorDomain = @\"WACAPIClientErrorDomain\";

@interface WACAPIClient ()
@property (nonatomic, strong) NSURLSession *session;
@end

@implementation WACAPIClient

- (instancetype)init {
    return [self initWithSession:[NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]]];
}

- (instancetype)initWithSession:(NSURLSession *)session {
    self = [super init];
    if (self) {
        _session = session ?: [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
    }
    return self;
}

- (void)GET:(NSString *)path
 parameters:(NSDictionary *)parameters
 completion:(WACAPIClientCompletion)completion {
    [self performMethod:@\"GET\" path:path parameters:parameters body:nil completion:completion];
}

- (void)POST:(NSString *)path
        body:(id)body
 completion:(WACAPIClientCompletion)completion {
    [self performMethod:@\"POST\" path:path parameters:nil body:body completion:completion];
}

- (void)PUT:(NSString *)path
       body:(id)body
 completion:(WACAPIClientCompletion)completion {
    [self performMethod:@\"PUT\" path:path parameters:nil body:body completion:completion];
}

- (void)DELETE:(NSString *)path
      completion:(WACAPIClientCompletion)completion {
    [self performMethod:@\"DELETE\" path:path parameters:nil body:nil completion:completion];
}

- (void)performMethod:(NSString *)method
                 path:(NSString *)path
           parameters:(NSDictionary *)parameters
                body:(id)body
          completion:(WACAPIClientCompletion)completion {
    if (path.length == 0) {
        if (completion) {
            completion(nil, nil, [NSError errorWithDomain:WACAPIClientErrorDomain code:-1 userInfo:@{NSLocalizedDescriptionKey: @\"Invalid path\"}]);
        }
        return;
    }

    NSString *base = [WACApiConfigStore currentBaseURL];
    NSURL *baseURL = [NSURL URLWithString:base];
    NSURL *url = [NSURL URLWithString:path relativeToURL:baseURL];
    if (!url) {
        if (completion) {
            completion(nil, nil, [NSError errorWithDomain:WACAPIClientErrorDomain code:-2 userInfo:@{NSLocalizedDescriptionKey: @\"Unable to build URL\"}]);
        }
        return;
    }

    if (parameters.count > 0) {
        NSURLComponents *components = [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:YES];
        NSMutableArray *queryItems = [NSMutableArray array];
        [parameters enumerateKeysAndObjectsUsingBlock:^(id key, id obj, BOOL *stop) {
            NSString *stringKey = [key description];
            NSString *value = [obj description];
            NSURLQueryItem *item = [NSURLQueryItem queryItemWithName:stringKey value:value];
            [queryItems addObject:item];
        }];
        components.queryItems = queryItems;
        if (components.URL) {
            url = components.URL;
        }
    }

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.HTTPMethod = method;
    [request setValue:@\"application/json\" forHTTPHeaderField:@\"Accept\"];

    NSString *token = [WACTokenStore currentToken];
    if (token.length > 0) {
        NSString *authHeader = [NSString stringWithFormat:@\"Bearer %@\", token];
        [request setValue:authHeader forHTTPHeaderField:@\"Authorization\"];
    }

    if (body) {
        if (![NSJSONSerialization isValidJSONObject:body]) {
            if (completion) {
                completion(nil, nil, [NSError errorWithDomain:WACAPIClientErrorDomain code:-3 userInfo:@{NSLocalizedDescriptionKey: @\"Invalid JSON body\"}]);
            }
            return;
        }
        NSData *data = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
        request.HTTPBody = data;
        [request setValue:@\"application/json\" forHTTPHeaderField:@\"Content-Type\"];
    }

    NSURLSessionDataTask *task = [self.session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) {
                    completion(nil, httpResponse, error);
                }
            });
            return;
        }

        NSInteger statusCode = httpResponse.statusCode;
        NSError *statusError = nil;
        if (statusCode < 200 || statusCode >= 300) {
            if (statusCode == 401) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [[NSNotificationCenter defaultCenter] postNotificationName:WACSessionExpiredNotification object:nil];
                });
            }
            statusError = [NSError errorWithDomain:WACAPIClientErrorDomain code:statusCode userInfo:@{NSLocalizedDescriptionKey: [NSHTTPURLResponse localizedStringForStatusCode:statusCode]}];
        }

        id jsonObject = nil;
        if (data.length > 0) {
            jsonObject = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:nil];
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) {
                completion(jsonObject, httpResponse, statusError);
            }
        });
    }];
    [task resume];
}

@end
