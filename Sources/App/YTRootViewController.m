#import "YTRootViewController.h"

#import "YTHomeViewController.h"
#import "YTPixelView.h"
#import "YTWatchViewController.h"

@interface YTRootViewController ()
@property (nonatomic, strong) YTHomeViewController *home;
@property (nonatomic, strong) UINavigationController *navigation;
@property (nonatomic, strong) YTWatchViewController *watch;
@property (nonatomic, strong) UIPanGestureRecognizer *drag;
/// The corner of the small player.
@property (nonatomic) BOOL atLeft, atTop;
/// We turned the screen for the large picture, so we turn it back too.
@property (nonatomic) BOOL turnedScreen;
@end

@implementation YTRootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    __weak typeof(self) weakSelf = self;
    self.home = [[YTHomeViewController alloc] init];
    self.home.watch = ^(YTVideo *video) { [weakSelf watchVideo:video]; };
    self.navigation = [[UINavigationController alloc] initWithRootViewController:self.home];
    self.navigation.navigationBarHidden = YES;
    [self addChildViewController:self.navigation];
    [self.view addSubview:self.navigation.view];
    [self.navigation didMoveToParentViewController:self];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect bounds = self.view.bounds;
    self.navigation.view.frame = bounds;
    BOOL mini = self.watch.layout == YTWatchMini;
    self.navigation.view.hidden = self.watch && !mini;
    if (!mini) {
        self.watch.view.frame = bounds;
        return;
    }
    CGSize size = [YTWatchViewController miniSize];
    CGFloat margin = YTPoints(8), top = YTPoints(48); // Below Home's bar.
    self.watch.view.frame = CGRectMake(self.atLeft ? margin : bounds.size.width - size.width - margin,
                                       self.atTop ? top : bounds.size.height - size.height - margin, size.width, size.height);
}

- (UIViewController *)screenInFront {
    return self.watch && self.watch.layout != YTWatchMini ? self.watch : self.navigation.topViewController;
}

- (UIViewController *)childViewControllerForStatusBarStyle {
    return [self screenInFront];
}

- (UIViewController *)childViewControllerForStatusBarHidden {
    return [self screenInFront];
}

#pragma mark - Watching

- (void)watchVideo:(YTVideo *)video {
    [self.view endEditing:YES];
    if (!self.watch) [self addWatch];
    [self.watch playVideo:video];
    self.watch.layout = YTWatchDetails;
}

- (void)addWatch {
    __weak typeof(self) weakSelf = self;
    self.watch = [[YTWatchViewController alloc] init];
    self.watch.layoutDidChange = ^{ [weakSelf watchDidChangeLayout]; };
    self.watch.close = ^{ [weakSelf closeWatch]; };
    [self addChildViewController:self.watch];
    self.watch.view.frame = self.view.bounds;
    [self.view addSubview:self.watch.view];
    [self.watch didMoveToParentViewController:self];
    self.drag = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(didDrag:)];
    self.drag.enabled = NO;
    [self.watch.view addGestureRecognizer:self.drag];
    [self screensDidChange];
}

- (void)closeWatch {
    if (!self.watch) return;
    [self.watch stop];
    [self.watch willMoveToParentViewController:nil];
    [self.watch.view removeFromSuperview];
    [self.watch removeFromParentViewController];
    self.watch = nil;
    [self screensDidChange];
    [self.home refresh];
}

- (void)watchDidChangeLayout {
    YTWatchLayout layout = self.watch.layout;
    self.drag.enabled = layout == YTWatchMini;
    if (layout == YTWatchMini) [self.home refresh];
    [self screensDidChange];

    BOOL portrait = self.view.bounds.size.width < self.view.bounds.size.height;
    if (layout == YTWatchExpanded && portrait) {
        self.turnedScreen = YES;
        [self turnScreenTo:UIDeviceOrientationLandscapeLeft];
    } else if (layout != YTWatchExpanded && self.turnedScreen) {
        self.turnedScreen = NO;
        [self turnScreenTo:UIDeviceOrientationPortrait];
    }
}

- (void)screensDidChange {
    [self.view setNeedsLayout];
    [self setNeedsStatusBarAppearanceUpdate];
}

/// iOS 9 has no public way to do this. If it does not work, the picture is large in portrait.
- (void)turnScreenTo:(UIDeviceOrientation)orientation {
    [[UIDevice currentDevice] setValue:@(orientation) forKey:@"orientation"];
    [UIViewController attemptRotationToDeviceOrientation];
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    // Turning the iPad upright brings the details back.
    if (size.width < size.height && self.watch.layout == YTWatchExpanded) {
        self.turnedScreen = NO;
        self.watch.layout = YTWatchDetails;
    }
}

- (void)didDrag:(UIPanGestureRecognizer *)drag {
    CGPoint way = [drag translationInView:self.view], center = self.watch.view.center;
    [drag setTranslation:CGPointZero inView:self.view];
    self.watch.view.center = CGPointMake(center.x + way.x, center.y + way.y);
    if (drag.state != UIGestureRecognizerStateEnded && drag.state != UIGestureRecognizerStateCancelled) return;
    self.atLeft = self.watch.view.center.x < CGRectGetMidX(self.view.bounds);
    self.atTop = self.watch.view.center.y < CGRectGetMidY(self.view.bounds);
    [self.view setNeedsLayout];
}

@end
