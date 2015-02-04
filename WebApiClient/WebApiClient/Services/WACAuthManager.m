#import \"WACAuthManager.h\"
#import \"WACAuthService.h\"
#import \"WACTokenStore.h\"

NSString * const WACAuthManagerDidLogoutNotification = @\"com.example.webapiclient.auth.logout\";

@interface WACAuthManager ()
@property (nonatomic, strong) WACAuthService *service;
@end

@implementation WACAuthManager

- (instancetype)init {
    return [self initWithAuthService:[[WACAuthService alloc] init]];
}

- (instancetype)initWithAuthService:(WACAuthService *)service {
    self = [super init];
    if (self) {
        _service = service ?: [[WACAuthService alloc] init];
    }
    return self;
}

- (BOOL)hasValidToken {
    return [WACTokenStore hasValidToken];
}

- (void)loginWithUsername:(NSString *)username
                 password:(NSString *)password
                completion:(WACAuthManagerCompletion)completion {
    [self.service passwordGrantWithUsername:username password:password completion:^(NSString *accessToken, NSTimeInterval expiresIn, NSError *error) {
        if (error || accessToken.length == 0) {
            if (completion) {
                completion(NO, error ?: [NSError errorWithDomain:@\"WACAuthManager\" code:-1 userInfo:@{NSLocalizedDescriptionKey: @\"Invalid token\"}]);
            }
            return;
        }
        [WACTokenStore saveToken:accessToken expiresIn:expiresIn];
        if (completion) {
            completion(YES, nil);
        }
    }];
}

- (void)logout {
    [WACTokenStore clear];
    [[NSNotificationCenter defaultCenter] postNotificationName:WACAuthManagerDidLogoutNotification object:nil];
}

@end
