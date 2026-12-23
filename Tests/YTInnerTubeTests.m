#import "YTInnerTube.h"
#import "YTTest.h"

static NSData *Data(NSString *string) {
    return [string dataUsingEncoding:NSUTF8StringEncoding];
}

static id Body(NSURLRequest *request) {
    NSData *body = [request HTTPBody];
    return body ? [NSJSONSerialization JSONObjectWithData:body options:0 error:NULL] : nil;
}

static void VisitorRequestIdentifiesAsVisionOS(void) {
    NSURLRequest *request = YTVisitorRequest();
    YTAssertEqual([[request URL] absoluteString], @"https://youtubei.googleapis.com/youtubei/v1/visitor_id?prettyPrint=false");
    YTAssertEqual([request HTTPMethod], @"POST");
    YTAssertEqual([request valueForHTTPHeaderField:@"Content-Type"], @"application/json");
    YTAssertEqual([request valueForHTTPHeaderField:@"User-Agent"], YTUserAgent);
    YTAssertEqual([request valueForHTTPHeaderField:@"X-YouTube-Client-Name"], @"101");
    YTAssertEqual([request valueForHTTPHeaderField:@"X-YouTube-Client-Version"], @"1.02");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.clientName"], @"VISIONOS");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.visitorData"], nil);
}

static void PlayerRequestCarriesVideoAndVisitor(void) {
    NSURLRequest *request = YTPlayerRequest(@"aqz-KE-bpKQ", @"visitor%3D");
    YTAssertEqual([[request URL] absoluteString], @"https://youtubei.googleapis.com/youtubei/v1/player?prettyPrint=false");
    YTAssertEqual([request valueForHTTPHeaderField:@"X-Goog-Visitor-Id"], @"visitor%3D");
    YTAssertEqual([Body(request) valueForKey:@"videoId"], @"aqz-KE-bpKQ");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.visitorData"], @"visitor%3D");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.clientName"], @"VISIONOS");
}

static void PlayerRequestAcceptsContentWarnings(void) {
    NSString *body = [[NSString alloc] initWithData:[YTPlayerRequest(@"aqz-KE-bpKQ", @"v") HTTPBody]
                                           encoding:NSUTF8StringEncoding];
    body = [body stringByReplacingOccurrencesOfString:@" " withString:@""];
    YTAssert([body rangeOfString:@"\"contentCheckOk\":true"].location != NSNotFound);
    YTAssert([body rangeOfString:@"\"racyCheckOk\":true"].location != NSNotFound);
}

static void SearchRequestAsksTheMobileSiteForVideos(void) {
    NSURLRequest *request = YTSearchRequest(@"big \"buck\" bunny");
    YTAssertEqual([[request URL] absoluteString], @"https://youtubei.googleapis.com/youtubei/v1/search?prettyPrint=false");
    YTAssertEqual([request valueForHTTPHeaderField:@"X-YouTube-Client-Name"], @"2");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.clientName"], @"MWEB");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.deviceModel"], nil);
    YTAssertEqual([Body(request) valueForKey:@"query"], @"big \"buck\" bunny");
    YTAssertEqual([Body(request) valueForKey:@"params"], @"EgIQAQ==");
}

static void NextSearchPageRequestCarriesOnlyTheContinuation(void) {
    NSURLRequest *request = YTNextSearchPageRequest(@"token");
    YTAssertEqual([[request URL] path], @"/youtubei/v1/search");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.clientName"], @"MWEB");
    YTAssertEqual([Body(request) valueForKey:@"continuation"], @"token");
    YTAssertEqual([Body(request) valueForKey:@"query"], nil);
}

static void ReadsVisitorData(void) {
    NSError *error = nil;
    YTAssertEqual(YTVisitorDataFromReply(Data(@"{\"responseContext\":{\"visitorData\":\"abc%3D\"}}"), &error), @"abc%3D");
    YTAssertEqual(error, nil);
}

static void ReadsPlaylistURL(void) {
    NSError *error = nil;
    NSData *reply = Data(@"{\"playabilityStatus\":{\"status\":\"OK\"},"
                         @"\"streamingData\":{\"hlsManifestUrl\":\"https://manifest.test/master.m3u8\"}}");
    YTAssertEqual([YTPlaylistURLFromPlayerReply(reply, &error) absoluteString], @"https://manifest.test/master.m3u8");
    YTAssertEqual(error, nil);
}

static void ReportsWhyYouTubeRefusedAVideo(void) {
    NSError *error = nil;
    NSData *reply = Data(@"{\"playabilityStatus\":{\"status\":\"LOGIN_REQUIRED\",\"reason\":\"Sign in to confirm you're not a bot\"}}");
    YTAssertEqual(YTPlaylistURLFromPlayerReply(reply, &error), nil);
    YTAssertEqual([error domain], YTInnerTubeErrorDomain);
    YTAssertEqual([error localizedDescription], @"LOGIN_REQUIRED: Sign in to confirm you're not a bot");
}

static void ReportsAPlayableVideoWithoutAPlaylist(void) {
    NSError *error = nil;
    YTAssertEqual(YTPlaylistURLFromPlayerReply(Data(@"{\"playabilityStatus\":{\"status\":\"OK\"}}"), &error), nil);
    YTAssertEqual([error localizedDescription], @"YouTube sent no HLS playlist");
}

static void ReportsUnexpectedReplies(void) {
    NSString *wrongTypes = @"{\"playabilityStatus\":{\"status\":\"OK\"},\"streamingData\":{\"hlsManifestUrl\":5},"
                           @"\"responseContext\":{\"visitorData\":null}}";
    NSArray *replies = @[ @"", @"<html></html>", @"[]", @"{}", @"{\"playabilityStatus\":[],\"responseContext\":1}", wrongTypes ];
    for (NSString *reply in replies) {
        NSError *error = nil;
        YTAssertEqual(YTPlaylistURLFromPlayerReply(Data(reply), &error), nil);
        YTAssert(error != nil);
        error = nil;
        YTAssertEqual(YTVisitorDataFromReply(Data(reply), &error), nil);
        YTAssert(error != nil);
    }
    YTAssertEqual(YTVisitorDataFromReply(Data(@"{}"), NULL), nil);
}

void YTRunInnerTubeTests(void) {
    VisitorRequestIdentifiesAsVisionOS();
    PlayerRequestCarriesVideoAndVisitor();
    PlayerRequestAcceptsContentWarnings();
    SearchRequestAsksTheMobileSiteForVideos();
    NextSearchPageRequestCarriesOnlyTheContinuation();
    ReadsVisitorData();
    ReadsPlaylistURL();
    ReportsWhyYouTubeRefusedAVideo();
    ReportsAPlayableVideoWithoutAPlaylist();
    ReportsUnexpectedReplies();
}
