#import \"WACLocalCacheStore.h\"

@implementation WACLocalCacheStore

+ (NSURL *)cacheDirectory {
    static NSURL *directory = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSFileManager *manager = [NSFileManager defaultManager];
        NSURL *base = [[manager URLsForDirectory:NSCachesDirectory inDomains:NSUserDomainMask] firstObject];
        if (!base) {
            base = [NSURL fileURLWithPath:NSTemporaryDirectory() isDirectory:YES];
        }
        NSURL *path = [base URLByAppendingPathComponent:@\"com.example.webapiclient\" isDirectory:YES];
        if (![manager fileExistsAtPath:path.path]) {
            [manager createDirectoryAtURL:path withIntermediateDirectories:YES attributes:nil error:nil];
        }
        directory = path;
    });
    return directory;
}

+ (NSURL *)fileURLForKey:(NSString *)key {
    if (key.length == 0) {
        return nil;
    }
    NSString *filename = [key stringByAppendingPathExtension:@\"json\"];
    return [[self cacheDirectory] URLByAppendingPathComponent:filename];
}

+ (NSArray *)loadJSONArrayForKey:(NSString *)key {
    NSURL *url = [self fileURLForKey:key];
    if (!url) {
        return nil;
    }
    NSData *data = [NSData dataWithContentsOfURL:url];
    if (!data) {
        return nil;
    }
    id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if ([json isKindOfClass:[NSArray class]]) {
        return json;
    }
    return nil;
}

+ (NSDictionary *)loadJSONObjectForKey:(NSString *)key {
    NSURL *url = [self fileURLForKey:key];
    if (!url) {
        return nil;
    }
    NSData *data = [NSData dataWithContentsOfURL:url];
    if (!data) {
        return nil;
    }
    id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if ([json isKindOfClass:[NSDictionary class]]) {
        return json;
    }
    return nil;
}

+ (void)saveJSONArray:(NSArray *)array forKey:(NSString *)key {
    if (!array || key.length == 0) {
        return;
    }
    NSURL *url = [self fileURLForKey:key];
    NSData *data = [NSJSONSerialization dataWithJSONObject:array options:0 error:nil];
    [data writeToURL:url atomically:YES];
}

+ (void)saveJSONObject:(NSDictionary *)dictionary forKey:(NSString *)key {
    if (!dictionary || key.length == 0) {
        return;
    }
    NSURL *url = [self fileURLForKey:key];
    NSData *data = [NSJSONSerialization dataWithJSONObject:dictionary options:0 error:nil];
    [data writeToURL:url atomically:YES];
}

@end
