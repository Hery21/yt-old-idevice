#import "YTMasterPlaylist.h"
#import "YTTest.h"

static NSString *const Header = @"#EXTM3U\n#EXT-X-INDEPENDENT-SEGMENTS\n"
    @"#EXT-X-MEDIA:URI=\"https://m.test/234\",TYPE=AUDIO,GROUP-ID=\"234\",NAME=\"Default\"\n";

static NSString *Variant(NSString *codecs, NSString *resolution, int fps, NSString *name) {
    return [NSString stringWithFormat:@"#EXT-X-STREAM-INF:BANDWIDTH=1000,CODECS=\"%@\",RESOLUTION=%@,"
                                      @"FRAME-RATE=%d,AUDIO=\"234\"\nhttps://m.test/%@\n",
                                      codecs, resolution, fps, name];
}

static NSString *Playlist(NSArray *variants) {
    return [Header stringByAppendingString:[variants componentsJoinedByString:@""]];
}

static void KeepsPlayableVariantsAndOtherLinesUnchanged(void) {
    NSString *playlist = Playlist(@[
        Variant(@"avc1.4D401F,mp4a.40.2", @"1280x720", 30, @"720"),
        Variant(@"avc1.640028,mp4a.40.2", @"1920x1080", 30, @"1080"),
    ]);
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 1080), playlist);
}

static void DropsCodecsWithoutHardwareDecoding(void) {
    NSString *h264 = Variant(@"avc1.4D401F,mp4a.40.2", @"1280x720", 30, @"h264");
    NSString *playlist = Playlist(@[
        Variant(@"vp09.00.31.08,mp4a.40.2", @"1280x720", 30, @"vp9"),
        h264,
        Variant(@"avc1.4D401F,opus", @"1280x720", 30, @"opus"),
    ]);
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 1080), Playlist(@[ h264 ]));
}

static void DropsVariantsThatDoNotNameTheirCodecs(void) {
    NSString *playlist = [Header stringByAppendingString:@"#EXT-X-STREAM-INF:BANDWIDTH=1000,RESOLUTION=1280x720\nhttps://m.test/unknown\n"];
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 1080), nil);
}

static void DropsVariantsTallerThanTheLimit(void) {
    NSString *p720 = Variant(@"avc1.4D401F,mp4a.40.2", @"1280x720", 30, @"720");
    NSString *playlist = Playlist(@[ p720, Variant(@"avc1.640028,mp4a.40.2", @"1920x1080", 30, @"1080") ]);
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 720), Playlist(@[ p720 ]));
}

static void MeasuresPortraitVideoByItsShortSide(void) {
    NSString *playlist = Playlist(@[ Variant(@"avc1.4D401F,mp4a.40.2", @"720x1280", 30, @"portrait") ]);
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 720), playlist);
}

static void AllowsHighFrameRatesOnlyUpTo720p(void) {
    NSString *p720 = Variant(@"avc1.4D4020,mp4a.40.2", @"1280x720", 60, @"720p60");
    NSString *playlist = Playlist(@[ p720, Variant(@"avc1.64002A,mp4a.40.2", @"1920x1080", 60, @"1080p60") ]);
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 1080), Playlist(@[ p720 ]));
}

static void AcceptsWindowsLineEndings(void) {
    NSString *playlist = Playlist(@[ Variant(@"avc1.4D401F,mp4a.40.2", @"1280x720", 30, @"720") ]);
    NSString *crlf = [playlist stringByReplacingOccurrencesOfString:@"\n" withString:@"\r\n"];
    YTAssertEqual(YTFilteredMasterPlaylist(crlf, 1080), playlist);
}

static void ReturnsNilWhenNothingIsPlayable(void) {
    YTAssertEqual(YTFilteredMasterPlaylist(Playlist(@[ Variant(@"vp09.00.31.08", @"1280x720", 30, @"vp9") ]), 1080), nil);
    YTAssertEqual(YTFilteredMasterPlaylist(@"<html>Not a playlist</html>", 1080), nil);
    YTAssertEqual(YTFilteredMasterPlaylist(@"#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1", 1080), nil);
}

void YTRunMasterPlaylistTests(void) {
    KeepsPlayableVariantsAndOtherLinesUnchanged();
    DropsCodecsWithoutHardwareDecoding();
    DropsVariantsThatDoNotNameTheirCodecs();
    DropsVariantsTallerThanTheLimit();
    MeasuresPortraitVideoByItsShortSide();
    AllowsHighFrameRatesOnlyUpTo720p();
    AcceptsWindowsLineEndings();
    ReturnsNilWhenNothingIsPlayable();
}
