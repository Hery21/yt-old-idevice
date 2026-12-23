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
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 0, nil), playlist);
}

static void DropsCodecsWithoutHardwareDecoding(void) {
    NSString *h264 = Variant(@"avc1.4D401F,mp4a.40.2", @"1280x720", 30, @"h264");
    NSString *playlist = Playlist(@[
        Variant(@"vp09.00.31.08,mp4a.40.2", @"1280x720", 30, @"vp9"),
        h264,
        Variant(@"avc1.4D401F,opus", @"1280x720", 30, @"opus"),
    ]);
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 0, nil), Playlist(@[ h264 ]));
}

static void DropsVariantsThatDoNotNameTheirCodecs(void) {
    NSString *playlist = [Header stringByAppendingString:@"#EXT-X-STREAM-INF:BANDWIDTH=1000,RESOLUTION=1280x720\nhttps://m.test/unknown\n"];
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 0, nil), nil);
}

static void NeverOffersMoreThan1080p(void) {
    NSString *p1080 = Variant(@"avc1.640028,mp4a.40.2", @"1920x1080", 30, @"1080");
    NSString *playlist = Playlist(@[ p1080, Variant(@"avc1.640032,mp4a.40.2", @"2560x1440", 30, @"1440") ]);
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 0, nil), Playlist(@[ p1080 ]));
}

static void KeepsOnlyTheChosenQuality(void) {
    NSString *p720 = Variant(@"avc1.4D401F,mp4a.40.2", @"1280x720", 30, @"720");
    NSString *playlist = Playlist(@[ Variant(@"avc1.4D401E,mp4a.40.2", @"854x480", 30, @"480"), p720,
                                     Variant(@"avc1.640028,mp4a.40.2", @"1920x1080", 30, @"1080") ]);
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 720, nil), Playlist(@[ p720 ]));
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 360, nil), nil);
}

static void ListsQualitiesByTheirUsualNames(void) {
    NSArray *expected = @[ [NSNumber numberWithInteger:1080], [NSNumber numberWithInteger:720], [NSNumber numberWithInteger:480] ];
    NSString *wideFilm = Playlist(@[
        Variant(@"avc1.4D401E,mp4a.40.2", @"854x364", 24, @"480"),
        Variant(@"avc1.640028,mp4a.40.2", @"1920x818", 24, @"1080"),
        Variant(@"avc1.4D401F,mp4a.40.2", @"1280x544", 24, @"720"),
        Variant(@"avc1.4D401F,mp4a.40.5", @"1280x544", 24, @"720 with another sound"),
        Variant(@"vp09.00.31.08,mp4a.40.2", @"640x272", 24, @"vp9"),
    ]);
    YTAssertEqual(YTPlaylistQualities(wideFilm), expected);
    NSString *portrait = Playlist(@[ Variant(@"avc1.4D401F,mp4a.40.2", @"720x1280", 30, @"portrait") ]);
    YTAssertEqual(YTPlaylistQualities(portrait), @[ [NSNumber numberWithInteger:720] ]);
    YTAssertEqual(YTPlaylistQualities(@"nonsense"), @[]);
}

static NSString *Sound(NSString *track, NSString *isDefault) {
    return [NSString stringWithFormat:@"#EXT-X-MEDIA:URI=\"https://m.test/%@\",TYPE=AUDIO,GROUP-ID=\"234\",NAME=\"%@\","
                                      @"DEFAULT=%@,AUTOSELECT=%@,YT-EXT-AUDIO-CONTENT-ID=\"%@\"\n", track, track, isDefault, isDefault, track];
}

static void KeepsOnlyTheOriginalSoundOfADubbedVideo(void) {
    NSString *variant = Variant(@"avc1.4D401F,mp4a.40.2", @"1280x720", 30, @"720");
    NSString *dubbed = [NSString stringWithFormat:@"#EXTM3U\n%@%@%@", Sound(@"de.3", @"YES"), Sound(@"ja.4", @"NO"), variant];
    NSString *original = [NSString stringWithFormat:@"#EXTM3U\n%@%@", Sound(@"ja.4", @"YES"), variant];
    YTAssertEqual(YTFilteredMasterPlaylist(dubbed, 0, @"ja.4"), original);
    YTAssertEqual(YTFilteredMasterPlaylist(dubbed, 0, nil), dubbed);
    YTAssertEqual(YTFilteredMasterPlaylist(dubbed, 0, @"fr.1"), dubbed);
}

static void AllowsHighFrameRatesOnlyUpTo720p(void) {
    NSString *p720 = Variant(@"avc1.4D4020,mp4a.40.2", @"1280x720", 60, @"720p60");
    NSString *playlist = Playlist(@[ p720, Variant(@"avc1.64002A,mp4a.40.2", @"1920x1080", 60, @"1080p60") ]);
    YTAssertEqual(YTFilteredMasterPlaylist(playlist, 0, nil), Playlist(@[ p720 ]));
}

static void AcceptsWindowsLineEndings(void) {
    NSString *playlist = Playlist(@[ Variant(@"avc1.4D401F,mp4a.40.2", @"1280x720", 30, @"720") ]);
    NSString *crlf = [playlist stringByReplacingOccurrencesOfString:@"\n" withString:@"\r\n"];
    YTAssertEqual(YTFilteredMasterPlaylist(crlf, 0, nil), playlist);
}

static void ReturnsNilWhenNothingIsPlayable(void) {
    YTAssertEqual(YTFilteredMasterPlaylist(Playlist(@[ Variant(@"vp09.00.31.08", @"1280x720", 30, @"vp9") ]), 0, nil), nil);
    YTAssertEqual(YTFilteredMasterPlaylist(@"<html>Not a playlist</html>", 0, nil), nil);
    YTAssertEqual(YTFilteredMasterPlaylist(@"#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1", 0, nil), nil);
}

void YTRunMasterPlaylistTests(void) {
    KeepsPlayableVariantsAndOtherLinesUnchanged();
    DropsCodecsWithoutHardwareDecoding();
    DropsVariantsThatDoNotNameTheirCodecs();
    NeverOffersMoreThan1080p();
    KeepsOnlyTheChosenQuality();
    ListsQualitiesByTheirUsualNames();
    KeepsOnlyTheOriginalSoundOfADubbedVideo();
    AllowsHighFrameRatesOnlyUpTo720p();
    AcceptsWindowsLineEndings();
    ReturnsNilWhenNothingIsPlayable();
}
