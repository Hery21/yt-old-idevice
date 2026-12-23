#import "YTInnerTube.h"
#import "YTTest.h"

static NSData *Data(NSString *string) {
    return [string dataUsingEncoding:NSUTF8StringEncoding];
}

static id Body(NSURLRequest *request) {
    NSData *body = [request HTTPBody];
    return body ? [NSJSONSerialization JSONObjectWithData:body options:0 error:NULL] : nil;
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

static void ReplacesTheClientFromAFile(void) {
    YTAssert(YTUseClient(Data(@"{\"id\":\"9\",\"userAgent\":\"UA\",\"client\":{\"clientName\":\"NEW\",\"clientVersion\":\"3\"}}")));
    NSURLRequest *request = YTSearchRequest(@"x");
    YTAssertEqual([Body(request) valueForKeyPath:@"context.client.clientName"], @"NEW");
    YTAssertEqual([request valueForHTTPHeaderField:@"X-YouTube-Client-Name"], @"9");
    YTAssertEqual([request valueForHTTPHeaderField:@"X-YouTube-Client-Version"], @"3");
    YTAssertEqual([request valueForHTTPHeaderField:@"User-Agent"], @"UA");
    for (NSString *file in @[ @"", @"nonsense", @"[]", @"{}", @"{\"id\":9,\"userAgent\":\"UA\",\"client\":{}}" ]) {
        YTAssert(!YTUseClient(Data(file)));
        YTAssertEqual([Body(YTSearchRequest(@"x")) valueForKeyPath:@"context.client.clientName"], @"NEW");
    }
    YTAssert(YTUseClient(nil));
    YTAssertEqual([Body(YTSearchRequest(@"x")) valueForKeyPath:@"context.client.clientName"], @"MWEB");
}

void YTRunInnerTubeTests(void) {
    ReplacesTheClientFromAFile();
    SearchRequestAsksTheMobileSiteForVideos();
    NextPageRequestCarriesOnlyTheContinuation();
    BrowsesChannelsPlaylistsAndRelatedVideos();
}
