#import "YTTest.h"

int YTTestFailures = 0;

void YTRunInnerTubeTests(void);
void YTRunMasterPlaylistTests(void);

int main(void) {
    @autoreleasepool {
        YTRunInnerTubeTests();
        YTRunMasterPlaylistTests();
    }
    fprintf(stderr, YTTestFailures ? "%d checks failed\n" : "All tests passed\n", YTTestFailures);
    return YTTestFailures != 0;
}
