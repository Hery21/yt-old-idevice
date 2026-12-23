#import "YTEmbed.h"
#import "YTTest.h"

static BOOL Has(NSString *page, NSString *part) {
    return page && [page rangeOfString:part].location != NSNotFound;
}

static NSURL *Origin(void) {
    return YTEmbedOrigin(@"io.Test.App");
}

static void TellsWhoEmbedsThePlayer(void) {
    YTAssertEqual([Origin() absoluteString], @"https://io.test.app");
    NSString *page = YTEmbedPage(@"a_z-KE1bpKQ", 61.7, YES, NO, Origin());
    YTAssert(Has(page, @"https://www.youtube.com/embed/a_z-KE1bpKQ?"));
    YTAssert(Has(page, @"&amp;origin=https://io.test.app"));
    YTAssert(Has(page, @"referrerpolicy=\"strict-origin-when-cross-origin\""));
}

static void ShowsEitherControls(void) {
    NSString *ours = YTEmbedPage(@"a_z-KE1bpKQ", 61.7, YES, NO, Origin()), *theirs = YTEmbedPage(@"a_z-KE1bpKQ", 0, NO, NO, Origin());
    YTAssert(Has(ours, @"&amp;start=61"));
    YTAssert(Has(ours, @"&amp;controls=0") && !Has(theirs, @"&amp;controls=0"));
    // Its full-screen key would do nothing in our app, which has its own.
    YTAssert(Has(theirs, @"&amp;fs=0"));
    // Both report what they do, so that the position is kept.
    YTAssert(Has(ours, @"https://www.youtube.com/iframe_api") && Has(theirs, @"https://www.youtube.com/iframe_api"));
}

static void ShowsSubtitlesIfWanted(void) {
    YTAssert(Has(YTEmbedPage(@"a_z-KE1bpKQ", 0, YES, YES, Origin()), @"&amp;cc_load_policy=1"));
    YTAssert(!Has(YTEmbedPage(@"a_z-KE1bpKQ", 0, YES, NO, Origin()), @"cc_load_policy"));
}

static void RefusesWhatIsNotAnID(void) {
    // It would become part of a page that runs scripts.
    for (NSString *text in @[ @"", @"short", @"a_z-KE1bpKQ\"><script>", @"\"onload=1//" ]) {
        YTAssertEqual(YTEmbedPage(text, 0, YES, NO, Origin()), nil);
    }
}

static void NamesTheQualityYouTubeChose(void) {
    YTAssertEqual(YTEmbedQualityText(@"hd720"), @"Auto (720p)");
    YTAssertEqual(YTEmbedQualityText(@"large"), @"Auto (480p)");
    YTAssertEqual(YTEmbedQualityText(@"tiny"), @"Auto (144p)");
    YTAssertEqual(YTEmbedQualityText(@"unknown"), @"Auto");
    YTAssertEqual(YTEmbedQualityText(nil), @"Auto");
}

static void ExplainsProblems(void) {
    YTAssertEqual(YTEmbedProblem(150), YTEmbedProblem(101));
    YTAssert(Has(YTEmbedProblem(101), @"only"));
    YTAssert(Has(YTEmbedProblem(100), @"gone"));
    YTAssert(Has(YTEmbedProblem(42), @"42"));
}

void YTRunEmbedTests(void) {
    TellsWhoEmbedsThePlayer();
    ShowsEitherControls();
    ShowsSubtitlesIfWanted();
    RefusesWhatIsNotAnID();
    NamesTheQualityYouTubeChose();
    ExplainsProblems();
}
