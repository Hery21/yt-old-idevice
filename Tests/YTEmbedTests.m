#import "YTEmbed.h"
#import "YTTest.h"

void YTRunEmbedTests(void) {
    YTAssertEqual([YTEmbedOrigin(@"io.Test.App") absoluteString], @"https://io.test.app");
    NSString *page = YTEmbedPage(@"a_z-KE1bpKQ", 61.7);
    YTAssert([page rangeOfString:@"src=\"https://www.youtube.com/embed/a_z-KE1bpKQ?playsinline=1&amp;autoplay=1&amp;start=61\""].location != NSNotFound);
    YTAssert([page rangeOfString:@"referrerpolicy=\"strict-origin-when-cross-origin\""].location != NSNotFound);
    YTAssert([page rangeOfString:@"allowfullscreen"].location != NSNotFound);
}
