#import \"WACProduit.h\"

static NSString * const kReferenceKey = @\"Reference\";
static NSString * const kDesignationKey = @\"Designation\";
static NSString * const kUnitPriceKey = @\"PrixUnitaire\";

@implementation WACProduit {
    NSString *_reference;
    NSString *_designation;
    NSDecimalNumber *_unitPrice;
}

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (instancetype)initWithReference:(NSString *)reference
                      designation:(NSString *)designation
                         unitPrice:(NSDecimalNumber *)unitPrice {
    self = [super init];
    if (self) {
        _reference = [reference copy];
        _designation = [designation copy];
        _unitPrice = unitPrice ? [unitPrice copy] : [NSDecimalNumber zero];
    }
    return self;
}

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
    NSString *reference = dictionary[kReferenceKey];
    NSString *designation = dictionary[kDesignationKey];
    id priceValue = dictionary[kUnitPriceKey];
    NSDecimalNumber *unitPrice = [self.class decimalFromValue:priceValue];
    return [self initWithReference:reference designation:designation unitPrice:unitPrice];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *reference = [coder decodeObjectOfClass:[NSString class] forKey:kReferenceKey];
    NSString *designation = [coder decodeObjectOfClass:[NSString class] forKey:kDesignationKey];
    NSDecimalNumber *price = [coder decodeObjectOfClass:[NSDecimalNumber class] forKey:kUnitPriceKey];
    return [self initWithReference:reference designation:designation unitPrice:price];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    if (self.reference) {
        [coder encodeObject:self.reference forKey:kReferenceKey];
    }
    if (self.designation) {
        [coder encodeObject:self.designation forKey:kDesignationKey];
    }
    if (self.unitPrice) {
        [coder encodeObject:self.unitPrice forKey:kUnitPriceKey];
    }
}

- (id)copyWithZone:(NSZone *)zone {
    return [[[self class] allocWithZone:zone] initWithReference:self.reference designation:self.designation unitPrice:self.unitPrice];
}

- (NSDictionary *)dictionaryRepresentation {
    NSMutableDictionary *dictionary = [NSMutableDictionary dictionary];
    if (self.reference) {
        dictionary[kReferenceKey] = self.reference;
    }
    if (self.designation) {
        dictionary[kDesignationKey] = self.designation;
    }
    if (self.unitPrice) {
        dictionary[kUnitPriceKey] = self.unitPrice;
    }
    return [dictionary copy];
}

+ (NSDecimalNumber *)decimalFromValue:(id)value {
    if (!value || value == [NSNull null]) {
        return [NSDecimalNumber zero];
    }
    if ([value isKindOfClass:[NSDecimalNumber class]]) {
        return value;
    }
    if ([value isKindOfClass:[NSNumber class]]) {
        return [NSDecimalNumber decimalNumberWithDecimal:[value decimalValue]];
    }
    if ([value isKindOfClass:[NSString class]]) {
        return [NSDecimalNumber decimalNumberWithString:value];
    }
    return [NSDecimalNumber zero];
}

- (NSString *)reference {
    return _reference;
}

- (NSString *)designation {
    return _designation;
}

- (NSDecimalNumber *)unitPrice {
    return _unitPrice;
}

@end
