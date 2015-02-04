#import \"WACDetailFacture.h\"
#import \"WACProduit.h\"

static NSString * const kProductKey = @\"Produit\";
static NSString * const kQuantityKey = @\"Quantite\";
static NSString * const kUnitPriceKeyDetail = @\"PrixUnitaire\";
static NSString * const kLineTotalKey = @\"TotalLigne\";

@implementation WACDetailFacture {
    WACProduit *_product;
    NSInteger _quantity;
    NSDecimalNumber *_unitPrice;
    NSDecimalNumber *_lineTotal;
}

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (instancetype)initWithProduct:(WACProduit *)product
                       quantity:(NSInteger)quantity
                      unitPrice:(NSDecimalNumber *)unitPrice
                       lineTotal:(NSDecimalNumber *)lineTotal {
    self = [super init];
    if (self) {
        _product = product ? [product copy] : nil;
        _quantity = quantity;
        _unitPrice = unitPrice ? [unitPrice copy] : [NSDecimalNumber zero];
        _lineTotal = lineTotal ? [lineTotal copy] : [NSDecimalNumber zero];
    }
    return self;
}

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
    NSDictionary *productDict = dictionary[kProductKey];
    WACProduit *product = nil;
    if ([productDict isKindOfClass:[NSDictionary class]]) {
        product = [[WACProduit alloc] initWithDictionary:productDict];
    }
    NSInteger quantity = 0;
    id quantityValue = dictionary[kQuantityKey];
    if ([quantityValue respondsToSelector:@selector(integerValue)]) {
        quantity = [quantityValue integerValue];
    }
    NSDecimalNumber *unitPrice = [WACProduit decimalFromValue:dictionary[kUnitPriceKeyDetail]];
    NSDecimalNumber *lineTotal = [WACProduit decimalFromValue:dictionary[kLineTotalKey]];
    return [self initWithProduct:product quantity:quantity unitPrice:unitPrice lineTotal:lineTotal];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    WACProduit *product = [coder decodeObjectOfClass:[WACProduit class] forKey:kProductKey];
    NSInteger quantity = [coder decodeIntegerForKey:kQuantityKey];
    NSDecimalNumber *unitPrice = [coder decodeObjectOfClass:[NSDecimalNumber class] forKey:kUnitPriceKeyDetail];
    NSDecimalNumber *lineTotal = [coder decodeObjectOfClass:[NSDecimalNumber class] forKey:kLineTotalKey];
    return [self initWithProduct:product quantity:quantity unitPrice:unitPrice lineTotal:lineTotal];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    if (self.product) {
        [coder encodeObject:self.product forKey:kProductKey];
    }
    [coder encodeInteger:self.quantity forKey:kQuantityKey];
    if (self.unitPrice) {
        [coder encodeObject:self.unitPrice forKey:kUnitPriceKeyDetail];
    }
    if (self.lineTotal) {
        [coder encodeObject:self.lineTotal forKey:kLineTotalKey];
    }
}

- (id)copyWithZone:(NSZone *)zone {
    return [[[self class] allocWithZone:zone] initWithProduct:self.product quantity:self.quantity unitPrice:self.unitPrice lineTotal:self.lineTotal];
}

- (NSDictionary *)dictionaryRepresentation {
    NSMutableDictionary *dictionary = [NSMutableDictionary dictionary];
    if (self.product) {
        dictionary[kProductKey] = [self.product dictionaryRepresentation];
    }
    dictionary[kQuantityKey] = @(self.quantity);
    if (self.unitPrice) {
        dictionary[kUnitPriceKeyDetail] = self.unitPrice;
    }
    if (self.lineTotal) {
        dictionary[kLineTotalKey] = self.lineTotal;
    }
    return [dictionary copy];
}

- (WACProduit *)product {
    return _product;
}

- (NSInteger)quantity {
    return _quantity;
}

- (NSDecimalNumber *)unitPrice {
    return _unitPrice;
}

- (NSDecimalNumber *)lineTotal {
    return _lineTotal;
}

@end
