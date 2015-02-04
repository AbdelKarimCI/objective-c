#import \"WACFacture.h\"
#import \"WACClient.h\"
#import \"WACDetailFacture.h\"

static NSString * const kNumberKey = @\"Numero\";
static NSString * const kIssueDateKey = @\"DateEmission\";
static NSString * const kClientKey = @\"Client\";
static NSString * const kDetailsKey = @\"Details\";
static NSString * const kTotalKey = @\"TotalHT\";

@implementation WACFacture {
    NSString *_number;
    NSDate *_issueDate;
    WACClient *_client;
    NSArray<WACDetailFacture *> *_details;
    NSDecimalNumber *_totalHT;
}

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (instancetype)initWithNumber:(NSString *)number
                      issueDate:(NSDate *)issueDate
                          client:(WACClient *)client
                         details:(NSArray<WACDetailFacture *> *)details
                         totalHT:(NSDecimalNumber *)totalHT {
    self = [super init];
    if (self) {
        _number = [number copy];
        _issueDate = [issueDate copy];
        _client = client ? [client copy] : nil;
        _details = details ? [[NSArray alloc] initWithArray:details copyItems:YES] : @[];
        _totalHT = totalHT ? [totalHT copy] : [NSDecimalNumber zero];
    }
    return self;
}

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
    NSString *number = dictionary[kNumberKey];
    NSDate *issueDate = [[self class] dateFromValue:dictionary[kIssueDateKey]];
    WACClient *client = nil;
    NSDictionary *clientDict = dictionary[kClientKey];
    if ([clientDict isKindOfClass:[NSDictionary class]]) {
        client = [[WACClient alloc] initWithDictionary:clientDict];
    }
    NSArray *rawDetails = dictionary[kDetailsKey];
    NSMutableArray *details = [NSMutableArray array];
    if ([rawDetails isKindOfClass:[NSArray class]]) {
        for (id item in rawDetails) {
            if ([item isKindOfClass:[NSDictionary class]]) {
                WACDetailFacture *detail = [[WACDetailFacture alloc] initWithDictionary:item];
                if (detail) {
                    [details addObject:detail];
                }
            }
        }
    }
    NSDecimalNumber *total = [WACProduit decimalFromValue:dictionary[kTotalKey]];
    return [self initWithNumber:number issueDate:issueDate client:client details:details totalHT:total];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *number = [coder decodeObjectOfClass:[NSString class] forKey:kNumberKey];
    NSDate *issueDate = [coder decodeObjectOfClass:[NSDate class] forKey:kIssueDateKey];
    WACClient *client = [coder decodeObjectOfClass:[WACClient class] forKey:kClientKey];
    NSSet *classes = [NSSet setWithObjects:[NSArray class], [WACDetailFacture class], nil];
    NSArray *details = [coder decodeObjectOfClasses:classes forKey:kDetailsKey];
    NSDecimalNumber *total = [coder decodeObjectOfClass:[NSDecimalNumber class] forKey:kTotalKey];
    return [self initWithNumber:number issueDate:issueDate client:client details:details totalHT:total];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    if (self.number) {
        [coder encodeObject:self.number forKey:kNumberKey];
    }
    if (self.issueDate) {
        [coder encodeObject:self.issueDate forKey:kIssueDateKey];
    }
    if (self.client) {
        [coder encodeObject:self.client forKey:kClientKey];
    }
    if (self.details) {
        [coder encodeObject:self.details forKey:kDetailsKey];
    }
    if (self.totalHT) {
        [coder encodeObject:self.totalHT forKey:kTotalKey];
    }
}

- (id)copyWithZone:(NSZone *)zone {
    return [[[self class] allocWithZone:zone] initWithNumber:self.number issueDate:self.issueDate client:self.client details:self.details totalHT:self.totalHT];
}

- (NSDictionary *)dictionaryRepresentation {
    NSMutableDictionary *dictionary = [NSMutableDictionary dictionary];
    if (self.number) {
        dictionary[kNumberKey] = self.number;
    }
    if (self.issueDate) {
        dictionary[kIssueDateKey] = [[[self class] iso8601Formatter] stringFromDate:self.issueDate];
    }
    if (self.client) {
        dictionary[kClientKey] = [self.client dictionaryRepresentation];
    }
    if (self.details) {
        NSMutableArray *rawDetails = [NSMutableArray arrayWithCapacity:self.details.count];
        for (WACDetailFacture *detail in self.details) {
            [rawDetails addObject:[detail dictionaryRepresentation]];
        }
        dictionary[kDetailsKey] = rawDetails;
    }
    if (self.totalHT) {
        dictionary[kTotalKey] = self.totalHT;
    }
    return [dictionary copy];
}

+ (NSDateFormatter *)iso8601Formatter {
    static NSDateFormatter *formatter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@\"en_US_POSIX\"];
        formatter.timeZone = [NSTimeZone timeZoneWithAbbreviation:@\"UTC\"];
        formatter.dateFormat = @\"yyyy-MM-dd'T'HH:mm:ss'Z'\";
    });
    return formatter;
}

+ (NSDate *)dateFromValue:(id)value {
    if (!value || value == [NSNull null]) {
        return nil;
    }
    if ([value isKindOfClass:[NSDate class]]) {
        return value;
    }
    if ([value isKindOfClass:[NSString class]]) {
        NSDate *date = [[self iso8601Formatter] dateFromString:value];
        if (!date) {
            NSDateFormatter *fallback = [[NSDateFormatter alloc] init];
            fallback.locale = [NSLocale localeWithLocaleIdentifier:@\"en_US_POSIX\"];
            fallback.timeZone = [NSTimeZone timeZoneWithAbbreviation:@\"UTC\"];
            fallback.dateFormat = @\"yyyy-MM-dd\";
            date = [fallback dateFromString:value];
        }
        return date;
    }
    return nil;
}

- (NSString *)number {
    return _number;
}

- (NSDate *)issueDate {
    return _issueDate;
}

- (WACClient *)client {
    return _client;
}

- (NSArray<WACDetailFacture *> *)details {
    return _details;
}

- (NSDecimalNumber *)totalHT {
    return _totalHT;
}

@end
