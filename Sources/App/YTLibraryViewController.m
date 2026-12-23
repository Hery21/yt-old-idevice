#import "YTLibraryViewController.h"

#import "YTLibrary.h"
#import "YTSettings.h"
#import "YTVideo.h"

@interface YTLibraryViewController ()
@property (nonatomic, strong) UISegmentedControl *kindControl;
@end

@implementation YTLibraryViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.kindControl = [[UISegmentedControl alloc] initWithItems:@[ @"History", @"Watch later" ]];
    self.kindControl.selectedSegmentIndex = 0;
    [self.kindControl addTarget:self action:@selector(show) forControlEvents:UIControlEventValueChanged];
    self.navigationItem.titleView = self.kindControl;

    __weak typeof(self) weakSelf = self;
    self.removeVideo = ^(YTVideo *video) {
        if (weakSelf.kindControl.selectedSegmentIndex == 0) {
            [YTSharedLibrary() removeFromHistory:video.videoID];
        } else {
            [YTSharedLibrary() setVideo:video inWatchLater:NO];
        }
        [weakSelf show];
    };
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self show];
}

- (void)show {
    if (self.kindControl.selectedSegmentIndex == 0) {
        [self showVideos:[YTSharedLibrary() history] message:@"Videos you watch appear here"];
    } else {
        [self showVideos:[YTSharedLibrary() watchLater] message:@"Hold a video to keep it for later"];
    }
}

@end
