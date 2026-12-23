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
    YTAssertEqual([request valueForHTTPHeaderField:@"User-Agent"], YTPlayerUserAgent());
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

static void NextPageRequestCarriesOnlyTheContinuation(void) {
    NSURLRequest *request = YTNextPageRequest(YTSearchRequest(@"bunny"), @"token");
    YTAssertEqual([[request URL] path], @"/youtubei/v1/search");
    YTAssertEqual([[YTNextPageRequest(YTPlaylistRequest(@"PL1"), @"token") URL] path], @"/youtubei/v1/browse");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.clientName"], @"MWEB");
    YTAssertEqual([Body(request) valueForKey:@"continuation"], @"token");
    YTAssertEqual([Body(request) valueForKey:@"query"], nil);
}

static void BrowsesChannelsPlaylistsAndRelatedVideos(void) {
    NSURLRequest *videos = YTChannelVideosRequest(@"UC1"), *playlists = YTChannelPlaylistsRequest(@"UC1");
    YTAssertEqual([[videos URL] path], @"/youtubei/v1/browse");
    YTAssertEqual([Body(videos) valueForKey:@"browseId"], @"UC1");
    YTAssertEqual([Body(videos) valueForKey:@"params"], @"EgZ2aWRlb3PyBgQKAjoA");
    YTAssertEqual([Body(playlists) valueForKey:@"params"], @"EglwbGF5bGlzdHPyBgQKAkIA");
    YTAssertEqual([Body(YTPlaylistRequest(@"PL1")) valueForKey:@"browseId"], @"VLPL1");
    NSURLRequest *related = YTRelatedVideosRequest(@"x");
    YTAssertEqual([[related URL] path], @"/youtubei/v1/next");
    YTAssertEqual([Body(related) valueForKey:@"videoId"], @"x");
}

static void ReplacesClientsFromAFile(void) {
    YTAssert(YTUseClients(Data(@"{\"player\":{\"id\":\"9\",\"userAgent\":\"UA\",\"client\":{\"clientName\":\"NEW\",\"clientVersion\":\"3\"}}}")));
    NSURLRequest *request = YTPlayerRequest(@"x", @"v");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.clientName"], @"NEW");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.visitorData"], @"v");
    YTAssertEqual([request valueForHTTPHeaderField:@"X-YouTube-Client-Name"], @"9");
    YTAssertEqual([request valueForHTTPHeaderField:@"X-YouTube-Client-Version"], @"3");
    YTAssertEqual([request valueForHTTPHeaderField:@"User-Agent"], @"UA");
    YTAssertEqual(YTPlayerUserAgent(), @"UA");
    // What the file does not mention stays as it is built in.
    YTAssertEqual([Body(YTSearchRequest(@"x")) valueForKeyPath:@"context.client.clientName"], @"MWEB");
    YTAssert(YTUseClients(nil));
    YTAssertEqual([Body(YTPlayerRequest(@"x", @"v")) valueForKeyPath:@"context.client.clientName"], @"VISIONOS");
}

static void IgnoresABadClientFile(void) {
    for (NSString *file in @[ @"nonsense", @"[]", @"{}", @"{\"player\":5}", @"{\"player\":{\"id\":\"9\"}}",
                              @"{\"player\":{\"id\":9,\"userAgent\":\"UA\",\"client\":{}}}" ]) {
        YTAssert(!YTUseClients(Data(file)));
        YTAssertEqual([Body(YTPlayerRequest(@"x", @"v")) valueForKeyPath:@"context.client.clientName"], @"VISIONOS");
    }
}

static void ReadsVisitorData(void) {
    NSError *error = nil;
    YTAssertEqual(YTVisitorDataFromReply(Data(@"{\"responseContext\":{\"visitorData\":\"abc%3D\"}}"), &error), @"abc%3D");
    YTAssertEqual(error, nil);
}

static void ReportsUnexpectedReplies(void) {
    NSString *wrongTypes = @"{\"playabilityStatus\":{\"status\":\"OK\"},\"streamingData\":{\"hlsManifestUrl\":5},"
                           @"\"responseContext\":{\"visitorData\":null}}";
    NSArray *replies = @[ @"", @"<html></html>", @"[]", @"{}", @"{\"playabilityStatus\":[],\"responseContext\":1}", wrongTypes ];
    for (NSString *reply in replies) {
        NSError *error = nil;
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
    NextPageRequestCarriesOnlyTheContinuation();
    BrowsesChannelsPlaylistsAndRelatedVideos();
    ReplacesClientsFromAFile();
    IgnoresABadClientFile();
    ReadsVisitorData();
    ReportsUnexpectedReplies();
}
