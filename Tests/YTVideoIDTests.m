#import "YTTest.h"
#import "YTVideoID.h"

static NSString *const ID = @"a_z-KE1bpKQ";

static void AcceptsABareID(void) {
    YTAssertEqual(YTVideoIDFromText(ID), ID);
    YTAssertEqual(YTVideoIDFromText(@"  a_z-KE1bpKQ\n"), ID);
}

static void FindsTheIDInEveryKindOfLink(void) {
    NSArray *links = @[
        @"https://www.youtube.com/watch?v=a_z-KE1bpKQ",
        @"https://m.youtube.com/watch?v=a_z-KE1bpKQ&t=42s",
        @"http://youtube.com/watch?app=desktop&list=PL123&v=a_z-KE1bpKQ",
        @"https://music.youtube.com/watch?v=a_z-KE1bpKQ&feature=share",
        @"youtu.be/a_z-KE1bpKQ",
        @"https://youtu.be/a_z-KE1bpKQ?si=abcdefghijklmnop",
        @"https://www.youtube.com/shorts/a_z-KE1bpKQ",
        @"https://www.youtube.com/live/a_z-KE1bpKQ?feature=shared",
        @"https://www.youtube.com/embed/a_z-KE1bpKQ",
        @"Watch this: https://youtu.be/a_z-KE1bpKQ, it is good",
    ];
    for (NSString *link in links) YTAssertEqual(YTVideoIDFromText(link), ID);
}

static void RejectsEverythingElse(void) {
    NSArray *texts = @[
        @"", @"big buck bunny", @"tooShort", @"a_z-KE1bpKQx", @"https://www.youtube.com/",
        @"https://youtu.be/tooShort", @"https://youtu.be/a_z-KE1bpKQx",
        @"https://example.com/watch?v=a_z-KE1bpKQ", @"https://www.youtube.com/playlist?list=a_z-KE1bpKQ",
    ];
    for (NSString *text in texts) YTAssertEqual(YTVideoIDFromText(text), nil);
    YTAssertEqual(YTVideoIDFromText(nil), nil);
}

void YTRunVideoIDTests(void) {
    AcceptsABareID();
    FindsTheIDInEveryKindOfLink();
    RejectsEverythingElse();
}
