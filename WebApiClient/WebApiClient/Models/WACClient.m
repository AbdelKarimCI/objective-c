#import \"WACClient.h\"

static NSString * const kIdentifierKey = @\"Identifiant\";
static NSString * const kNameKey = @\"Nom\";
static NSString * const kEmailKey = @\"Email\";

@implementation WACClient {
    NSString *_identifier;
    NSString *_name;
    NSString *_email;
}

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (instancetype)initWithIdentifier:(NSString *)identifier
                               name:(NSString *)name
                               email:(NSString *)email {
    self = [super init];
    if (self) {
        _identifier = [identifier copy];
        _name = [name copy];
        _email = [email copy];
    }
    return self;
}

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
    NSString *identifier = dictionary[kIdentifierKey];
    NSString *name = dictionary[kNameKey];
    NSString *email = dictionary[kEmailKey];
    return [self initWithIdentifier:identifier name:name email:email];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *identifier = [coder decodeObjectOfClass:[NSString class] forKey:kIdentifierKey];
    NSString *name = [coder decodeObjectOfClass:[NSString class] forKey:kNameKey];
    NSString *email = [coder decodeObjectOfClass:[NSString class] forKey:kEmailKey];
    return [self initWithIdentifier:identifier name:name email:email];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.identifier forKey:kIdentifierKey];
    if (self.name) {
        [coder encodeObject:self.name forKey:kNameKey];
    }
    if (self.email) {
        [coder encodeObject:self.email forKey:kEmailKey];
    }
}

- (id)copyWithZone:(NSZone *)zone {
    return [[[self class] allocWithZone:zone] initWithIdentifier:self.identifier name:self.name email:self.email];
}

- (NSDictionary *)dictionaryRepresentation {
    NSMutableDictionary *dictionary = [NSMutableDictionary dictionary];
    if (self.identifier) {
        dictionary[kIdentifierKey] = self.identifier;
    }
    if (self.name) {
        dictionary[kNameKey] = self.name;
    }
    if (self.email) {
        dictionary[kEmailKey] = self.email;
    }
    return [dictionary copy];
}

- (NSString *)displayName {
    if (self.name.length > 0) {
        return self.name;
    }
    return self.identifier;
}

- (NSString *)identifier {
    return _identifier;
}

- (NSString *)name {
    return _name;
}

- (NSString *)email {
    return _email;
}

@end
