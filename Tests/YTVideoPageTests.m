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

static void ReadsOtherKindsOfLists(void) {
    // Playlists, related videos and the desktop site use other names for the same things.
    for (NSString *kind in @[ @"videoRenderer", @"compactVideoRenderer", @"playlistVideoRenderer", @"gridVideoRenderer" ]) {
        YTVideo *video = [[Page([NSString stringWithFormat:
            @"{\"a\":[{\"%@\":{\"videoId\":\"x\",\"title\":{\"simpleText\":\"Buck\"},\"lengthText\":{\"simpleText\":\"1:02\"},"
            @"\"viewCountText\":{\"simpleText\":\"5 views\"},\"shortBylineText\":{\"runs\":[{\"text\":\"Blender\"}]}}}]}", kind]) videos] firstObject];
        YTAssertEqual([video videoID], @"x");
        YTAssertEqual([video title], @"Buck");
        YTAssertEqual([video length], @"1:02");
        YTAssertEqual([video details], @"5 views");
        YTAssertEqual([video channel], @"Blender");
    }
}

static NSString *Lockup(NSString *type, NSString *contentID, NSString *image) {
    return [NSString stringWithFormat:
        @"{\"lockupViewModel\":{\"contentType\":\"LOCKUP_CONTENT_TYPE_%@\",\"contentId\":\"%@\",\"contentImage\":%@,"
        @"\"metadata\":{\"lockupMetadataViewModel\":{\"title\":{\"content\":\"Buck\"},\"metadata\":{\"contentMetadataViewModel\":{\"metadataRows\":["
        @"{\"metadataParts\":[{\"text\":{\"content\":\"Blender\",\"commandRuns\":[{\"onTap\":{\"innertubeCommand\":{\"browseEndpoint\":{\"browseId\":\"UC1\"}}}}]}}]},"
        @"{\"metadataParts\":[{\"text\":{\"content\":\"9M views\"}},{\"text\":{\"content\":\"18 years ago\"}}]}]}}}}}}", type, contentID, image];
}

static void ReadsTheNewerListFormat(void) {
    NSString *image = @"{\"thumbnailViewModel\":{\"overlays\":[{\"thumbnailBottomOverlayViewModel\":{\"badges\":["
                      @"{\"thumbnailBadgeViewModel\":{\"text\":\"9:57\"}}]}}]}}";
    YTVideo *video = [[Page([NSString stringWithFormat:@"{\"a\":[%@]}", Lockup(@"VIDEO", @"x", image)]) videos] firstObject];
    YTAssertEqual([video videoID], @"x");
    YTAssertEqual([video title], @"Buck");
    YTAssertEqual([video channel], @"Blender");
    YTAssertEqual([video channelID], @"UC1");
    YTAssertEqual([video length], @"9:57");
    YTAssertEqual([video details], @"9M views · 18 years ago");
}

static void ReadsPlaylistsApartFromVideos(void) {
    NSString *image = @"{\"collectionThumbnailViewModel\":{\"primaryThumbnail\":{\"thumbnailViewModel\":{\"image\":{\"sources\":["
                      @"{\"url\":\"https://i.test/pl.jpg\"}]}}}}}";
    YTVideoPage *page = Page([NSString stringWithFormat:@"{\"a\":[%@,%@,{\"compactPlaylistRenderer\":{\"playlistId\":\"PL2\","
                                                        @"\"title\":{\"simpleText\":\"Old\"},\"thumbnail\":{\"thumbnails\":[{\"url\":\"https://i.test/2.jpg\"}]}}}]}",
                                                        Lockup(@"PLAYLIST", @"PL1", image), Lockup(@"ALBUM", @"no", @"{}")]);
    YTAssertEqual([page videos], @[]);
    NSArray *expected = @[ @"PL1", @"PL2" ];
    YTAssertEqual([[page playlists] valueForKey:@"playlistID"], expected);
    YTPlaylist *first = [[page playlists] firstObject];
    YTAssertEqual([first title], @"Buck");
    YTAssertEqual([[first thumbnailURL] absoluteString], @"https://i.test/pl.jpg");
    YTPlaylist *second = [[page playlists] lastObject];
    YTAssertEqual([second title], @"Old");
    YTAssertEqual([[second thumbnailURL] absoluteString], @"https://i.test/2.jpg");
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
    ReadsOtherKindsOfLists();
    ReadsTheNewerListFormat();
    ReadsPlaylistsApartFromVideos();
    ToleratesMissingDetails();
    SkipsWhatItCannotRead();
    TellsNoResultsFromABadReply();
}
