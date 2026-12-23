#import "YTCues.h"
#import "YTTest.h"

static NSArray *Cues(NSString *json) {
    return YTCuesFromData([json dataUsingEncoding:NSUTF8StringEncoding]);
}

static void ReadsCues(void) {
    NSArray *cues = Cues(@"{\"events\":[{\"tStartMs\":0,\"dDurationMs\":9000},"
                         @"{\"tStartMs\":1500,\"dDurationMs\":2000,\"segs\":[{\"utf8\":\"Hello \"},{\"utf8\":\"there\\n\"},{\"x\":1}]},"
                         @"{\"tStartMs\":1600,\"dDurationMs\":100,\"aAppend\":1,\"segs\":[{\"utf8\":\"\\n\"}]},{\"segs\":5},7]}");
    YTAssert([cues count] == 1);
    YTCue *cue = [cues firstObject];
    YTAssertEqual([cue text], @"Hello there");
    YTAssert([cue start] == 1.5 && [cue end] == 3.5);
}

static void TellsNoCuesFromABadFile(void) {
    YTAssertEqual(Cues(@"{\"events\":[]}"), @[]);
    YTAssertEqual(Cues(@""), nil);
    YTAssertEqual(Cues(@"{}"), nil);
    YTAssertEqual(Cues(@"<transcript/>"), nil);
}

static void FindsTheCueForATime(void) {
    NSArray *cues = Cues(@"{\"events\":[{\"tStartMs\":1000,\"dDurationMs\":3000,\"segs\":[{\"utf8\":\"one\"}]},"
                         @"{\"tStartMs\":3000,\"dDurationMs\":2000,\"segs\":[{\"utf8\":\"two\"}]}]}");
    YTAssertEqual(YTCueTextAt(cues, 0.9), nil);
    YTAssertEqual(YTCueTextAt(cues, 1), @"one");
    YTAssertEqual(YTCueTextAt(cues, 3), @"two");
    YTAssertEqual(YTCueTextAt(cues, 4.9), @"two");
    YTAssertEqual(YTCueTextAt(cues, 5), nil);
    YTAssertEqual(YTCueTextAt(nil, 5), nil);
}

void YTRunCuesTests(void) {
    ReadsCues();
    TellsNoCuesFromABadFile();
    FindsTheCueForATime();
}
