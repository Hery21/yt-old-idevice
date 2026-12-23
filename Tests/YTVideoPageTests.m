#import "YTTest.h"
#import "YTVideo.h"
#import "YTVideoPage.h"

static NSString *VideoJSON(NSString *videoID) {
    return [NSString stringWithFormat:
        @"{\"videoWithContextRenderer\":{\"videoId\":\"%@\","
        @"\"headline\":{\"runs\":[{\"text\":\"Big \"},{\"text\":\"Buck\"}]},"
        @"\"shortBylineText\":{\"runs\":[{\"text\":\"Blender\",\"navigationEndpoint\":{\"browseEndpoint\":{\"browseId\":\"UC123\"}}}]},"
        @"\"lengthText\":{\"runs\":[{\"text\":\"10:35\"}]},"
        @"\"shortViewCountText\":{\"runs\":[{\"text\":\"23M views\"}]},"
        @"\"publishedTimeText\":{\"runs\":[{\"text\":\"12 years ago\"}]}}}", videoID];
}

static YTVideoPage *Page(NSString *json) {
    NSError *error = nil;
    YTVideoPage *page = YTVideoPageFromReply([json dataUsingEncoding:NSUTF8StringEncoding], &error);
    YTAssert((page == nil) == (error != nil));
    return page;
}

static NSString *FirstPage(void) {
    return [NSString stringWithFormat:
        @"{\"contents\":{\"sectionListRenderer\":{\"contents\":[{\"itemSectionRenderer\":{\"contents\":[%@,{\"adRenderer\":{}},%@]}},"
        @"{\"continuationItemRenderer\":{\"continuationEndpoint\":{\"continuationCommand\":{\"token\":\"next\"}}}}]}}}",
        VideoJSON(@"first"), VideoJSON(@"second")];
}

static void ReadsVideosInOrder(void) {
    NSArray *videos = [Page(FirstPage()) videos];
    NSArray *expected = @[ @"first", @"second" ];
    YTAssertEqual([videos valueForKey:@"videoID"], expected);
}

static void ReadsWhatAListShowsOfAVideo(void) {
    YTVideo *video = [[Page(FirstPage()) videos] firstObject];
    YTAssertEqual([video title], @"Big Buck");
    YTAssertEqual([video channel], @"Blender");
    YTAssertEqual([video channelID], @"UC123");
    YTAssertEqual([video length], @"10:35");
    YTAssertEqual([video details], @"23M views · 12 years ago");
    YTAssertEqual([[video thumbnailURL] absoluteString], @"https://i.ytimg.com/vi/first/mqdefault.jpg");
}

static void ReadsTheNextPage(void) {
    YTAssertEqual([Page(FirstPage()) continuation], @"next");
    YTVideoPage *last = Page([NSString stringWithFormat:
        @"{\"onResponseReceivedCommands\":[{\"appendContinuationItemsAction\":{\"continuationItems\":[%@]}}]}", VideoJSON(@"third")]);
    YTAssertEqual([[last videos] valueForKey:@"videoID"], @[ @"third" ]);
    YTAssertEqual([last continuation], nil);
}

static void ToleratesMissingDetails(void) {
    YTVideo *live = [[Page(@"{\"a\":[{\"videoWithContextRenderer\":{\"videoId\":\"live\","
                           @"\"shortViewCountText\":{\"runs\":[{\"text\":\"5 watching\"}]}}}]}") videos] firstObject];
    YTAssertEqual([live videoID], @"live");
    YTAssertEqual([live title], nil);
    YTAssertEqual([live length], nil);
    YTAssertEqual([live details], @"5 watching");
}

static void SkipsWhatItCannotRead(void) {
    YTVideoPage *page = Page(@"{\"a\":[{\"videoWithContextRenderer\":{\"headline\":5}},{\"videoWithContextRenderer\":null},"
                             @"{\"videoWithContextRenderer\":{\"videoId\":\"ok\",\"headline\":{\"runs\":[7,{\"text\":null}]}}},"
                             @"{\"continuationItemRenderer\":[]}]}");
    YTAssertEqual([[page videos] valueForKey:@"videoID"], @[ @"ok" ]);
    YTAssertEqual([[[page videos] firstObject] title], nil);
    YTAssertEqual([page continuation], nil);
}

static void TellsNoResultsFromABadReply(void) {
    YTAssertEqual([Page(@"{}") videos], @[]);
    YTAssertEqual(Page(@""), nil);
    YTAssertEqual(Page(@"<html></html>"), nil);
    YTAssertEqual(Page(@"[]"), nil);
}

void YTRunVideoPageTests(void) {
    ReadsVideosInOrder();
    ReadsWhatAListShowsOfAVideo();
    ReadsTheNextPage();
    ToleratesMissingDetails();
    SkipsWhatItCannotRead();
    TellsNoResultsFromABadReply();
}
