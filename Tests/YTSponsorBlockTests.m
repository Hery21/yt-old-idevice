#import "YTSponsorBlock.h"
#import "YTTest.h"

static NSArray *Segments(NSString *json) {
    return YTSkipSegmentsFromReply([json dataUsingEncoding:NSUTF8StringEncoding], @"x");
}

static NSString *const Reply = @"[{\"videoID\":\"other\",\"segments\":[{\"segment\":[1,2],\"actionType\":\"skip\"}]},"
                               @"{\"videoID\":\"x\",\"segments\":[{\"segment\":[10.5,20],\"actionType\":\"skip\"},"
                               @"{\"segment\":[30,40],\"actionType\":\"mute\"},{\"segment\":[19,25],\"actionType\":\"skip\"},"
                               @"{\"segment\":[50],\"actionType\":\"skip\"},{\"segment\":[\"a\",\"b\"],\"actionType\":\"skip\"},5]}]";

static void AsksOnlyForWhatItSkips(void) {
    YTAssertEqual([YTSkipSegmentsURL(@"ab12") absoluteString],
                  @"https://sponsor.ajay.app/api/skipSegments/ab12?categories=%5B%22sponsor%22,%22selfpromo%22,%22interaction%22%5D&actionType=skip");
}

static void ReadsOnlyThisVideosPartsToSkip(void) {
    YTAssert([Segments(Reply) count] == 2);
    YTAssertEqual([[Segments(Reply) firstObject] firstObject], [NSNumber numberWithDouble:10.5]);
    YTAssertEqual(Segments(@"[]"), @[]);
    YTAssertEqual(Segments(@"Not Found"), @[]);
    YTAssertEqual(Segments(@"{}"), @[]);
    YTAssertEqual(Segments(@""), @[]);
}

static void FindsWhereToGoOn(void) {
    NSArray *segments = Segments(Reply);
    YTAssert(YTSkipTarget(segments, 10) < 0);
    // The two parts overlap, so one jump passes both.
    YTAssert(YTSkipTarget(segments, 10.5) == 25);
    YTAssert(YTSkipTarget(segments, 22) == 25);
    YTAssert(YTSkipTarget(segments, 25) < 0);
    YTAssert(YTSkipTarget(@[], 5) < 0);
}

void YTRunSponsorBlockTests(void) {
    AsksOnlyForWhatItSkips();
    ReadsOnlyThisVideosPartsToSkip();
    FindsWhereToGoOn();
}
