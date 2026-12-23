#import "YTGoogle.h"
#import "YTTest.h"

static NSData *Data(NSString *string) {
    return [string dataUsingEncoding:NSUTF8StringEncoding];
}

static NSString *Body(NSURLRequest *request) {
    return [[NSString alloc] initWithData:[request HTTPBody] encoding:NSUTF8StringEncoding];
}

static YTGoogleClient *Client(void) {
    return YTGoogleClientFromFile(Data(@"{\"installed\":{\"client_id\":\"id.test\",\"client_secret\":\"s&t\",\"redirect_uris\":[]}}"));
}

static void ReadsTheClientFile(void) {
    YTAssertEqual([Client() clientID], @"id.test");
    YTAssertEqual([Client() secret], @"s&t");
    for (NSString *file in @[ @"", @"{}", @"{\"installed\":{\"client_id\":\"x\"}}", @"[]" ]) {
        YTAssertEqual(YTGoogleClientFromFile(Data(file)), nil);
    }
}

static void AsksForACodeThatOnlyReads(void) {
    NSURLRequest *request = YTDeviceCodeRequest(Client());
    YTAssertEqual([[request URL] absoluteString], @"https://oauth2.googleapis.com/device/code");
    YTAssertEqual([request HTTPMethod], @"POST");
    YTAssertEqual([request valueForHTTPHeaderField:@"Content-Type"], @"application/x-www-form-urlencoded");
    YTAssertEqual(Body(request), @"client_id=id.test&scope=https%3A%2F%2Fwww.googleapis.com%2Fauth%2Fyoutube.readonly");
}

static void ReadsTheCode(void) {
    NSError *error = nil;
    YTDeviceCode *code = YTDeviceCodeFromReply(Data(@"{\"device_code\":\"secret\",\"user_code\":\"ABCD-EFGH\",\"expires_in\":1800,"
                                                    @"\"interval\":7,\"verification_url\":\"https://www.google.com/device\"}"), &error);
    YTAssertEqual([code deviceCode], @"secret");
    YTAssertEqual([code userCode], @"ABCD-EFGH");
    YTAssertEqual([code address], @"google.com/device");
    YTAssert([code interval] == 7 && [code lifetime] == 1800);
    YTAssertEqual(YTDeviceCodeFromReply(Data(@"{\"error\":\"invalid_client\"}"), &error), nil);
    YTAssertEqual([error localizedDescription], @"Google says: invalid_client");
}

static void WaitsForTheToken(void) {
    YTAssertEqual(Body(YTTokenRequest(Client(), @"dev/1")), @"client_id=id.test&client_secret=s%26t&device_code=dev%2F1"
                                                            @"&grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code");
    NSError *error = nil;
    YTAssertEqual(YTAccessTokenFromReply(Data(@"{\"access_token\":\"token\"}"), &error), @"token");
    YTAssertEqual(YTAccessTokenFromReply(Data(@"{\"error\":\"authorization_pending\"}"), &error), nil);
    YTAssertEqual(YTAccessTokenFromReply(Data(@"{\"error\":\"slow_down\"}"), &error), nil);
    YTAssertEqual(error, nil);
    YTAssertEqual(YTAccessTokenFromReply(Data(@"{\"error\":\"access_denied\"}"), &error), nil);
    YTAssertEqual([error localizedDescription], @"Google says: access_denied");
    error = nil;
    YTAssertEqual(YTAccessTokenFromReply(Data(@"<html>"), &error), nil);
    YTAssert(error != nil);
}

static void ReadsSubscriptions(void) {
    NSURLRequest *request = YTSubscriptionsRequest(@"token", @"p/2");
    YTAssertEqual([[request URL] absoluteString], @"https://www.googleapis.com/youtube/v3/subscriptions?part=snippet&mine=true&maxResults=50&pageToken=p%2F2");
    YTAssertEqual([request valueForHTTPHeaderField:@"Authorization"], @"Bearer token");
    YTAssert([[[YTSubscriptionsRequest(@"token", nil) URL] absoluteString] hasSuffix:@"maxResults=50"]);

    NSError *error = nil;
    NSString *next = @"old";
    NSArray *channels = YTSubscriptionsFromReply(Data(@"{\"nextPageToken\":\"more\",\"items\":[{\"snippet\":{\"title\":\"Blender\",\"channelId\":\"me\","
                                                      @"\"resourceId\":{\"channelId\":\"UC1\"}}},{\"snippet\":5}]}"), &next, &error);
    NSArray *expected = @[ @{ @"id" : @"UC1", @"name" : @"Blender" } ];
    YTAssertEqual(channels, expected);
    YTAssertEqual(next, @"more");
    YTAssertEqual(YTSubscriptionsFromReply(Data(@"{\"items\":[]}"), &next, &error), @[]);
    YTAssertEqual(next, nil);
    YTAssertEqual(YTSubscriptionsFromReply(Data(@"{\"error\":{\"message\":\"API not enabled\"}}"), &next, &error), nil);
    YTAssertEqual([error localizedDescription], @"Google says: API not enabled");
}

void YTRunGoogleTests(void) {
    ReadsTheClientFile();
    AsksForACodeThatOnlyReads();
    ReadsTheCode();
    WaitsForTheToken();
    ReadsSubscriptions();
    YTAssertEqual([[YTRevokeRequest(@"a/b") URL] absoluteString], @"https://oauth2.googleapis.com/revoke");
    YTAssertEqual(Body(YTRevokeRequest(@"a/b")), @"token=a%2Fb");
}
