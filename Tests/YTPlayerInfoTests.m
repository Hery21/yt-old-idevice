#import "YTPlayerInfo.h"
#import "YTTest.h"

static YTPlayerInfo *Info(NSString *json, NSString *expectedError) {
    NSError *error = nil;
    YTPlayerInfo *info = YTPlayerInfoFromReply([json dataUsingEncoding:NSUTF8StringEncoding], &error);
    YTAssert((info == nil) == (error != nil));
    YTAssertEqual([error localizedDescription], expectedError);
    return info;
}

static NSString *Reply(NSString *adaptiveFormats, NSString *more) {
    return [NSString stringWithFormat:@"{\"playabilityStatus\":{\"status\":\"OK\"},\"streamingData\":"
                                      @"{\"hlsManifestUrl\":\"https://m.test/master.m3u8\",\"adaptiveFormats\":[%@]}%@}",
                                      adaptiveFormats, more];
}

static void ReadsThePlaylistAndTheVideo(void) {
    YTPlayerInfo *info = Info(Reply(@"", @",\"videoDetails\":{\"title\":\"Sintel\",\"author\":\"Blender\",\"channelId\":\"UC1\"}"), nil);
    YTAssertEqual([[info playlistURL] absoluteString], @"https://m.test/master.m3u8");
    YTAssertEqual([info title], @"Sintel");
    YTAssertEqual([info channel], @"Blender");
    YTAssertEqual([info channelID], @"UC1");
    YTAssertEqual([info audioTrackID], nil);
    YTAssertEqual([info captions], @[]);
}

static NSString *Sound(NSString *track, BOOL isDefault, NSString *xtags) {
    return [NSString stringWithFormat:@"{\"itag\":140,\"xtags\":\"%@\",\"audioTrack\":{\"id\":\"%@\",\"audioIsDefault\":%@}}",
                                      xtags, track, isDefault ? @"true" : @"false"];
}

static void PrefersTheOriginalSoundOverTheDefault(void) {
    // "acont" = "original" and "dubbed" as YouTube packs them: a protobuf in URL-safe Base64.
    NSString *original = @"ChEKBWFjb250EghvcmlnaW5hbA", *dubbed = @"Cg8KBWFjb250EgZkdWJiZWQ=";
    NSString *formats = [@[ Sound(@"en.3", YES, dubbed), Sound(@"ja.4", NO, original) ] componentsJoinedByString:@","];
    YTAssertEqual([Info(Reply(formats, @""), nil) audioTrackID], @"ja.4");
}

static void FallsBackToTheDefaultSound(void) {
    NSString *formats = [@[ Sound(@"de.3", NO, @"?"), Sound(@"en.4", YES, @"") ] componentsJoinedByString:@","];
    YTAssertEqual([Info(Reply(formats, @""), nil) audioTrackID], @"en.4");
}

static void ListsCaptions(void) {
    NSString *captions = @",\"captions\":{\"playerCaptionsTracklistRenderer\":{\"captionTracks\":["
                         @"{\"baseUrl\":\"https://c.test/en?a=1\",\"name\":{\"runs\":[{\"text\":\"English\"}]}},"
                         @"{\"baseUrl\":\"https://c.test/de\",\"name\":{\"simpleText\":\"German\"}},{\"name\":5}]}}";
    NSArray *tracks = [Info(Reply(@"", captions), nil) captions];
    NSArray *names = @[ @"English", @"German" ];
    YTAssertEqual([tracks valueForKey:@"name"], names);
    YTAssertEqual([[[tracks firstObject] URL] absoluteString], @"https://c.test/en?a=1&fmt=json3");
    YTAssertEqual([[[tracks lastObject] URL] absoluteString], @"https://c.test/de?fmt=json3");
}

static void ReportsWhyAVideoCannotPlay(void) {
    Info(@"{\"playabilityStatus\":{\"status\":\"LOGIN_REQUIRED\",\"reason\":\"Sign in to confirm you're not a bot\"}}",
         @"LOGIN_REQUIRED: Sign in to confirm you're not a bot");
    Info(@"{\"playabilityStatus\":{\"status\":\"ERROR\"}}", @"ERROR: no reason given");
    Info(@"{\"playabilityStatus\":{\"status\":\"OK\"}}", @"YouTube sent no HLS playlist");
    Info(@"{\"playabilityStatus\":{\"status\":\"OK\"},\"streamingData\":{\"hlsManifestUrl\":5}}", @"YouTube sent no HLS playlist");
    Info(@"<html></html>", @"YouTube sent an unexpected reply");
    Info(@"{}", @"Unknown status: no reason given");
}

void YTRunPlayerInfoTests(void) {
    ReadsThePlaylistAndTheVideo();
    PrefersTheOriginalSoundOverTheDefault();
    FallsBackToTheDefaultSound();
    ListsCaptions();
    ReportsWhyAVideoCannotPlay();
}
