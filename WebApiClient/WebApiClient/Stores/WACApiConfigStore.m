#import \"WACApiConfigStore.h\"

static NSString * const kDefaultsBaseURLKey = @\"com.example.webapiclient.baseurl\";
static NSString * const kDefaultBaseURL = @\"http://10.0.2.2:5000/\";

@implementation WACApiConfigStore

+ (NSString *)defaultBaseURL {
    return kDefaultBaseURL;
}

+ (NSString *)currentBaseURL {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *persisted = [defaults stringForKey:kDefaultsBaseURLKey];
    NSString *candidate = persisted.length > 0 ? persisted : kDefaultBaseURL;
    NSString *sanitized = [self sanitizeURL:candidate];
    if (sanitized.length == 0) {
        return kDefaultBaseURL;
    }
    return sanitized;
}

+ (BOOL)saveBaseURL:(NSString *)urlString {
    NSString *sanitized = [self sanitizeURL:urlString];
    if (sanitized.length == 0) {
        return NO;
    }
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:sanitized forKey:kDefaultsBaseURLKey];
    [defaults synchronize];
    return YES;
}

+ (NSString *)sanitizeURL:(NSString *)value {
    if (value.length == 0) {
        return nil;
    }
    NSString *trimmed = [value stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmed.length == 0) {
        return nil;
    }
    if (![trimmed hasSuffix:@\"/\"]) {
        trimmed = [trimmed stringByAppendingString:@\"/\"];
    }
    NSURL *url = [NSURL URLWithString:trimmed];
    if (!url || !url.scheme || !url.host) {
        return nil;
    }
    return trimmed;
}

@end
