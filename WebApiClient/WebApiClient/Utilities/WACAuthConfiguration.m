#import \"WACAuthConfiguration.h\"

static NSString * const kAuthAuthority = @\"https://adfs.example.com/adfs/\";
static NSString * const kAuthTokenPath = @\"oauth2/token\";
static NSString * const kAuthClientId = @\"urn:dotnet:client\";
static NSString * const kAuthResource = @\"urn:dotnet:api\";

@implementation WACAuthConfiguration

+ (NSString *)authority {
    return kAuthAuthority;
}

+ (NSString *)tokenPath {
    return kAuthTokenPath;
}

+ (NSURL *)tokenURL {
    NSString *authority = [self authority];
    NSURL *baseURL = [NSURL URLWithString:authority];
    return [NSURL URLWithString:[self tokenPath] relativeToURL:baseURL];
}

+ (NSString *)clientId {
    return kAuthClientId;
}

+ (NSString *)resource {
    return kAuthResource;
}

@end
