#import "YTRecommendations.h"
#import "YTTest.h"
#import "YTTimeText.h"
#import "YTVideo.h"

static NSArray *Videos(NSString *ids) {
    NSMutableArray *videos = [NSMutableArray array];
    for (NSString *videoID in [ids componentsSeparatedByString:@" "]) {
        YTVideo *video = [[YTVideo alloc] init];
        video.videoID = videoID;
        [videos addObject:video];
    }
    return videos;
}

static void MixesListsAndLeavesOutRepeats(void) {
    NSArray *lists = @[ Videos(@"a b c d"), Videos(@"x a y"), Videos(@"q") ];
    NSArray *mixed = YTRecommendedVideos(lists, @[ @"c", @"q" ]);
    YTAssertEqual([[mixed valueForKey:@"videoID"] componentsJoinedByString:@" "], @"a x b y d");
    YTAssertEqual(YTRecommendedVideos(@[], @[]), @[]);
}

static void WritesTimes(void) {
    YTAssertEqual(YTTimeText(0), @"0:00");
    YTAssertEqual(YTTimeText(9.9), @"0:09");
    YTAssertEqual(YTTimeText(211), @"3:31");
    YTAssertEqual(YTTimeText(3599), @"59:59");
    YTAssertEqual(YTTimeText(3730), @"1:02:10");
    YTAssertEqual(YTTimeText(-5), @"0:00");
    YTAssertEqual(YTTimeText(NAN), @"0:00");
    YTAssertEqual(YTTimeText(INFINITY), @"0:00");
}

void YTRunListTests(void) {
    MixesListsAndLeavesOutRepeats();
    WritesTimes();
}
