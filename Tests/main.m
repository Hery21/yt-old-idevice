#import "YTTest.h"

int YTTestFailures = 0;

void YTRunArtTests(void);
void YTRunEmbedTests(void);
void YTRunFeedTests(void);
void YTRunGoogleTests(void);
void YTRunInnerTubeTests(void);
void YTRunLibraryTests(void);
void YTRunListTests(void);
void YTRunSponsorBlockTests(void);
void YTRunVideoIDTests(void);
void YTRunVideoPageTests(void);

int main(void) {
    @autoreleasepool {
        YTRunArtTests();
        YTRunEmbedTests();
        YTRunFeedTests();
        YTRunGoogleTests();
        YTRunInnerTubeTests();
        YTRunLibraryTests();
        YTRunListTests();
        YTRunSponsorBlockTests();
        YTRunVideoIDTests();
        YTRunVideoPageTests();
    }
    fprintf(stderr, YTTestFailures ? "%d checks failed\n" : "All tests passed\n", YTTestFailures);
    return YTTestFailures != 0;
}
