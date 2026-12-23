#import "YTTest.h"

int YTTestFailures = 0;

void YTRunFeedTests(void);
void YTRunInnerTubeTests(void);
void YTRunLibraryTests(void);
void YTRunMasterPlaylistTests(void);
void YTRunPlayerInfoTests(void);
void YTRunVideoIDTests(void);
void YTRunVideoPageTests(void);

int main(void) {
    @autoreleasepool {
        YTRunFeedTests();
        YTRunInnerTubeTests();
        YTRunLibraryTests();
        YTRunMasterPlaylistTests();
        YTRunPlayerInfoTests();
        YTRunVideoIDTests();
        YTRunVideoPageTests();
    }
    fprintf(stderr, YTTestFailures ? "%d checks failed\n" : "All tests passed\n", YTTestFailures);
    return YTTestFailures != 0;
}
