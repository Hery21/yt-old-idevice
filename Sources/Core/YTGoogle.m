#import "YTGoogle.h"

#import "YTJSON.h"

@implementation YTGoogleClient
@synthesize clientID = _clientID;
@synthesize secret = _secret;
@end

@implementation YTDeviceCode
@synthesize deviceCode = _deviceCode;
@synthesize userCode = _userCode;
@synthesize address = _address;
@synthesize interval = _interval;
@synthesize lifetime = _lifetime;
@end

static NSString *Encoded(NSString *value) {
    NSMutableCharacterSet *allowed = [NSMutableCharacterSet characterSetWithCharactersInString:@"-._~"];
    [allowed addCharactersInRange:NSMakeRange('0', 10)];
    [allowed addCharactersInRange:NSMakeRange('A', 26)];
    [allowed addCharactersInRange:NSMakeRange('a', 26)];
    return [value stringByAddingPercentEncodingWithAllowedCharacters:allowed];
}

/// `fields` are names and values in turn.
static NSURLRequest *FormRequest(NSString *url, NSArray *fields) {
    NSMutableArray *pairs = [NSMutableArray array];
    for (NSUInteger i = 0; i + 1 < [fields count]; i += 2) {
        [pairs addObject:[NSString stringWithFormat:@"%@=%@", [fields objectAtIndex:i], Encoded([fields objectAtIndex:i + 1])]];
    }
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url]];
    [request setHTTPMethod:@"POST"];
    [request setHTTPBody:[[pairs componentsJoinedByString:@"&"] dataUsingEncoding:NSUTF8StringEncoding]];
    [request setValue:@"application/x-www-form-urlencoded" forHTTPHeaderField:@"Content-Type"];
    return request;
}

/// Google's own words for a problem, in either of its two forms. Nil if the reply reports none.
static NSString *Problem(NSDictionary *json) {
    return YTValueAt(json, @"error", [NSString class]) ?: YTValueAt(json, @"error.message", [NSString class]);
}

static NSError *GoogleError(NSDictionary *json) {
    return YTError([@"Google says: " stringByAppendingString:Problem(json) ?: @"nothing useful"]);
}

YTGoogleClient *YTGoogleClientFromFile(NSData *file) {
    NSDictionary *json = YTJSONObject(file, NULL);
    NSString *clientID = YTValueAt(json, @"installed.client_id", [NSString class]);
    NSString *secret = YTValueAt(json, @"installed.client_secret", [NSString class]);
    if (!clientID || !secret) return nil;
    YTGoogleClient *client = [[YTGoogleClient alloc] init];
    client.clientID = clientID;
    client.secret = secret;
    return client;
}

NSURLRequest *YTDeviceCodeRequest(YTGoogleClient *client) {
    return FormRequest(@"https://oauth2.googleapis.com/device/code",
                       @[ @"client_id", client.clientID, @"scope", @"https://www.googleapis.com/auth/youtube.readonly" ]);
}

YTDeviceCode *YTDeviceCodeFromReply(NSData *reply, NSError **error) {
    NSDictionary *json = YTJSONObject(reply, error);
    if (!json) return nil;
    YTDeviceCode *code = [[YTDeviceCode alloc] init];
    code.deviceCode = YTValueAt(json, @"device_code", [NSString class]);
    code.userCode = YTValueAt(json, @"user_code", [NSString class]);
    if (!code.deviceCode || !code.userCode) {
        if (error) *error = GoogleError(json);
        return nil;
    }
    NSString *address = YTValueAt(json, @"verification_url", [NSString class]) ?: @"google.com/device";
    for (NSString *start in @[ @"https://", @"www." ]) {
        if ([address hasPrefix:start]) address = [address substringFromIndex:[start length]];
    }
    code.address = address;
    code.interval = MAX([YTValueAt(json, @"interval", [NSNumber class]) doubleValue], 5);
    code.lifetime = [YTValueAt(json, @"expires_in", [NSNumber class]) doubleValue];
    return code;
}

NSURLRequest *YTTokenRequest(YTGoogleClient *client, NSString *deviceCode) {
    return FormRequest(@"https://oauth2.googleapis.com/token",
                       @[ @"client_id", client.clientID, @"client_secret", client.secret, @"device_code", deviceCode,
                          @"grant_type", @"urn:ietf:params:oauth:grant-type:device_code" ]);
}

NSString *YTAccessTokenFromReply(NSData *reply, NSError **error) {
    NSDictionary *json = YTJSONObject(reply, error);
    NSString *token = YTValueAt(json, @"access_token", [NSString class]);
    if (!json || token) return token;
    BOOL waiting = [@[ @"authorization_pending", @"slow_down" ] containsObject:Problem(json) ?: @""];
    if (!waiting && error) *error = GoogleError(json);
    return nil;
}

NSURLRequest *YTSubscriptionsRequest(NSString *accessToken, NSString *pageToken) {
    NSString *url = @"https://www.googleapis.com/youtube/v3/subscriptions?part=snippet&mine=true&maxResults=50";
    if (pageToken) url = [url stringByAppendingFormat:@"&pageToken=%@", Encoded(pageToken)];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url]];
    [request setValue:[@"Bearer " stringByAppendingString:accessToken] forHTTPHeaderField:@"Authorization"];
    return request;
}

NSArray *YTSubscriptionsFromReply(NSData *reply, NSString **nextPageToken, NSError **error) {
    *nextPageToken = nil;
    NSDictionary *json = YTJSONObject(reply, error);
    if (!json) return nil;
    NSArray *items = YTValueAt(json, @"items", [NSArray class]);
    if (!items) {
        if (error) *error = GoogleError(json);
        return nil;
    }
    NSMutableArray *channels = [NSMutableArray array];
    for (id item in items) {
        NSString *channelID = YTValueAt(item, @"snippet.resourceId.channelId", [NSString class]);
        NSString *name = YTValueAt(item, @"snippet.title", [NSString class]);
        if (channelID) [channels addObject:@{ @"id" : channelID, @"name" : name ?: @"" }];
    }
    *nextPageToken = YTValueAt(json, @"nextPageToken", [NSString class]);
    return channels;
}

NSURLRequest *YTRevokeRequest(NSString *accessToken) {
    return FormRequest(@"https://oauth2.googleapis.com/revoke", @[ @"token", accessToken ]);
}
