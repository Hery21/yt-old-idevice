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
    NSString *page = YTEmbedPage(@"a_z-KE1bpKQ", 61.7, Origin());
    YTAssert(Has(page, @"https://www.youtube.com/embed/a_z-KE1bpKQ?"));
    YTAssert(Has(page, @"&amp;origin=https://io.test.app"));
    YTAssert(Has(page, @"referrerpolicy=\"strict-origin-when-cross-origin\""));
}

static void KeepsYouTubesOwnMenu(void) {
    NSString *page = YTEmbedPage(@"a_z-KE1bpKQ", 61.7, Origin());
    YTAssert(Has(page, @"&amp;start=61"));
    // Only its menu can choose the quality and the language of the subtitles.
    YTAssert(page && !Has(page, @"controls=0"));
    // Its full-screen key would do nothing in our app, which has its own.
    YTAssert(Has(page, @"&amp;fs=0"));
    YTAssert(Has(page, @"https://www.youtube.com/iframe_api"));
}

static void RefusesWhatIsNotAnID(void) {
    // It would become part of a page that runs scripts.
    for (NSString *text in @[ @"", @"short", @"a_z-KE1bpKQ\"><script>", @"\"onload=1//" ]) {
        YTAssertEqual(YTEmbedPage(text, 0, Origin()), nil);
    }
}

static void NamesTheQuality(void) {
    YTAssertEqual(YTEmbedQualityText(@"hd720"), @"720p");
    YTAssertEqual(YTEmbedQualityText(@"large"), @"480p");
    YTAssertEqual(YTEmbedQualityText(@"tiny"), @"144p");
    YTAssertEqual(YTEmbedQualityText(@"unknown"), nil);
    YTAssertEqual(YTEmbedQualityText(nil), nil);
}

static void ExplainsProblems(void) {
    YTAssertEqual(YTEmbedProblem(150), YTEmbedProblem(101));
    YTAssert(Has(YTEmbedProblem(101), @"only"));
    YTAssert(Has(YTEmbedProblem(100), @"gone"));
    YTAssert(Has(YTEmbedProblem(42), @"42"));
}

void YTRunEmbedTests(void) {
    TellsWhoEmbedsThePlayer();
    KeepsYouTubesOwnMenu();
    RefusesWhatIsNotAnID();
    NamesTheQuality();
    ExplainsProblems();
}
