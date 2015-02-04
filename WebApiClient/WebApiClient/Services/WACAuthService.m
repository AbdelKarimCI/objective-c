#import \"WACAuthService.h\"
#import \"WACAuthConfiguration.h\"

static NSString * const WACAuthServiceErrorDomain = @\"WACAuthServiceErrorDomain\";

@interface WACAuthService ()
@property (nonatomic, strong) NSURLSession *session;
@end

@implementation WACAuthService

- (instancetype)init {
    NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration defaultSessionConfiguration];
    configuration.HTTPAdditionalHeaders = @{ @\"Accept\": @\"application/json\" };
    return [self initWithSession:[NSURLSession sessionWithConfiguration:configuration]];
}

- (instancetype)initWithSession:(NSURLSession *)session {
    self = [super init];
    if (self) {
        _session = session ?: [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
    }
    return self;
}

- (void)passwordGrantWithUsername:(NSString *)username
                         password:(NSString *)password
                        completion:(WACAuthServiceCompletion)completion {
    if (username.length == 0 || password.length == 0) {
        if (completion) {
            NSError *error = [NSError errorWithDomain:WACAuthServiceErrorDomain code:-1 userInfo:@{NSLocalizedDescriptionKey: @\"Missing credentials\"}];
            completion(nil, 0, error);
        }
        return;
    }

    NSURL *url = [WACAuthConfiguration tokenURL];
    if (!url) {
        if (completion) {
            NSError *error = [NSError errorWithDomain:WACAuthServiceErrorDomain code:-2 userInfo:@{NSLocalizedDescriptionKey: @\"Invalid token endpoint\"}];
            completion(nil, 0, error);
        }
        return;
    }

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.HTTPMethod = @\"POST\";
    [request setValue:@\"application/x-www-form-urlencoded\" forHTTPHeaderField:@\"Content-Type\"];

    NSDictionary *parameters = @{ @\"grant_type\": @\"password\",
                                   @\"resource\": [WACAuthConfiguration resource] ?: @\"\",
                                   @\"client_id\": [WACAuthConfiguration clientId] ?: @\"\",
                                   @\"username\": username ?: @\"\",
                                   @\"password\": password ?: @\"\" };
    NSMutableArray *parts = [NSMutableArray array];
    [parameters enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSString *value, BOOL *stop) {
        NSString *encodedKey = [self.class urlEncode:key];
        NSString *encodedValue = [self.class urlEncode:value];
        NSString *component = [NSString stringWithFormat:@\"%@=%@\", encodedKey, encodedValue];
        [parts addObject:component];
    }];
    NSString *bodyString = [parts componentsJoinedByString:@\"&\"];
    request.HTTPBody = [bodyString dataUsingEncoding:NSUTF8StringEncoding];

    NSURLSessionDataTask *task = [self.session dataTaskWithRequest:request
                                                 completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) {
                    completion(nil, 0, error);
                }
            });
            return;
        }

        if (httpResponse.statusCode < 200 || httpResponse.statusCode >= 300) {
            NSError *statusError = [NSError errorWithDomain:WACAuthServiceErrorDomain code:httpResponse.statusCode userInfo:@{NSLocalizedDescriptionKey: [NSHTTPURLResponse localizedStringForStatusCode:httpResponse.statusCode]}];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) {
                    completion(nil, 0, statusError);
                }
            });
            return;
        }

        id jsonObject = nil;
        if (data.length > 0) {
            jsonObject = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        }
        if (![jsonObject isKindOfClass:[NSDictionary class]]) {
            NSError *parseError = [NSError errorWithDomain:WACAuthServiceErrorDomain code:-3 userInfo:@{NSLocalizedDescriptionKey: @\"Unexpected response\"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) {
                    completion(nil, 0, parseError);
                }
            });
            return;
        }

        NSDictionary *dictionary = (NSDictionary *)jsonObject;
        NSString *token = dictionary[@\"access_token\"];
        NSTimeInterval expiresIn = 0;
        id expiresValue = dictionary[@\"expires_in\"];
        if ([expiresValue respondsToSelector:@selector(doubleValue)]) {
            expiresIn = [expiresValue doubleValue];
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) {
                completion(token, expiresIn, nil);
            }
        });
    }];

    [task resume];
}

+ (NSString *)urlEncode:(NSString *)value {
    if (!value) {
        return @\"\";
    }
    static NSCharacterSet *allowed = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSMutableCharacterSet *set = [[NSCharacterSet URLQueryAllowedCharacterSet] mutableCopy];
        [set removeCharactersInString:@\":#[]@!$&'()*+,;=\"];
        allowed = [set copy];
    });
    return [value stringByAddingPercentEncodingWithAllowedCharacters:allowed];
}

@end
