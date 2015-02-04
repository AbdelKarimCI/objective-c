#import \"WACTokenStore.h\"

static NSString * const kTokenKey = @\"com.example.webapiclient.token\";
static NSString * const kExpirationKey = @\"com.example.webapiclient.token.expiration\";

@implementation WACTokenStore

+ (void)saveToken:(NSString *)token expiresIn:(NSTimeInterval)expiresIn {
    if (token.length == 0) {
        [self clear];
        return;
    }
    NSDate *expirationDate = nil;
    if (expiresIn > 0) {
        expirationDate = [NSDate dateWithTimeIntervalSinceNow:expiresIn];
    }
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:token forKey:kTokenKey];
    if (expirationDate) {
        [defaults setObject:expirationDate forKey:kExpirationKey];
    } else {
        [defaults removeObjectForKey:kExpirationKey];
    }
    [defaults synchronize];
}

+ (NSString *)currentToken {
    return [[NSUserDefaults standardUserDefaults] stringForKey:kTokenKey];
}

+ (NSDate *)expirationDate {
    return [[NSUserDefaults standardUserDefaults] objectForKey:kExpirationKey];
}

+ (BOOL)hasValidToken {
    NSString *token = [self currentToken];
    if (token.length == 0) {
        return NO;
    }
    NSDate *expiration = [self expirationDate];
    if (!expiration) {
        return YES;
    }
    return ([expiration timeIntervalSinceNow] > 30.0);
}

+ (void)clear {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults removeObjectForKey:kTokenKey];
    [defaults removeObjectForKey:kExpirationKey];
    [defaults synchronize];
}

@end
