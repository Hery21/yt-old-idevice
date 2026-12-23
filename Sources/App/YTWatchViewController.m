#import "YTWatchViewController.h"

#import "YTEmbedView.h"
#import "YTForYou.h"
#import "YTInnerTube.h"
#import "YTKey.h"
#import "YTLabel.h"
#import "YTLibrary.h"
#import "YTPictureView.h"
#import "YTPlayback.h"
#import "YTPlayerControls.h"
#import "YTSettings.h"
#import "YTVideo.h"
#import "YTVideoGrid.h"

/// How long the bar stays in full screen after it was used.
static const NSTimeInterval BarTime = 4;

@interface YTWatchViewController () <YTPlaybackDelegate>
@property (nonatomic, strong) YTVideo *video;
@property (nonatomic, strong) YTPlayback *playback;
@property (nonatomic, copy) NSString *failure;
@property (nonatomic, strong) UIView *topBar;
@property (nonatomic, strong) YTKey *backKey;
@property (nonatomic, strong) YTPictureView *pictureView;
/// Over the picture if YouTube refused the video to our own player, or else nil.
@property (nonatomic, strong) YTEmbedView *embedView;
/// One in the user's theme for portrait, and a dark one for full screen.
@property (nonatomic, strong) YTPlayerControls *controls, *fullScreenControls;
@property (nonatomic, strong) YTLabel *titleLabel, *detailsLabel, *nextLabel;
@property (nonatomic, strong) YTKey *keepKey, *followKey;
@property (nonatomic, strong) UIView *line;
@property (nonatomic, strong) YTVideoGrid *grid;
@property (nonatomic, strong) UITextView *logView;
/// Wanted by the user in portrait.
@property (nonatomic) BOOL prefersFullScreen;
@property (nonatomic) BOOL barIsHidden;
@end

@implementation YTWatchViewController

- (instancetype)initWithVideo:(YTVideo *)video {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _video = video;
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - Views

- (void)viewDidLoad {
    [super viewDidLoad];
    YTTheme theme = YTCurrentTheme();
    self.view.backgroundColor = YTUIColor(theme.background);

    self.topBar = [[UIView alloc] init];
    self.topBar.backgroundColor = YTUIColor(theme.bar);
    self.pictureView = [[YTPictureView alloc] init];
    [self.pictureView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(didTapPicture)]];
    self.controls = [self controlsWithTheme:theme];
    self.fullScreenControls = [self controlsWithTheme:YTThemeWithID(YTThemeDenim)];
    self.backKey = [YTKey keyWithIcon:YTIconBack name:@"Back" target:self action:@selector(goBack)];
    self.titleLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];
    self.titleLabel.numberOfLines = 2;
    self.detailsLabel = [YTLabel labelWithFont:YTQuietFont() color:theme.quietText];
    self.keepKey = [YTKey keyWithTitle:@"Keep" target:self action:@selector(toggleKept)];
    self.followKey = [YTKey keyWithTitle:@"Follow" target:self action:@selector(toggleFollowed)];
    self.line = [[UIView alloc] init];
    self.line.backgroundColor = YTUIColor(theme.track);
    self.nextLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];

    __weak typeof(self) weakSelf = self;
    self.grid = [[YTVideoGrid alloc] init];
    self.grid.select = ^(YTVideo *video) { [weakSelf playVideo:video]; };
    self.grid.hold = ^(YTVideo *video) { YTShowVideoMenu(video, weakSelf.view); };

    self.logView = [[UITextView alloc] init];
    self.logView.editable = NO;
    self.logView.font = [UIFont fontWithName:@"Menlo" size:11];
    self.logView.textColor = YTUIColor(theme.text);
    self.logView.backgroundColor = YTUIColor(theme.background);

    // The picture covers everything before it in full screen, but not its own bar and the back key.
    for (UIView *view in @[ self.topBar, self.controls, self.titleLabel, self.detailsLabel, self.keepKey, self.followKey, self.line,
                            self.nextLabel, self.grid, self.logView, self.pictureView, self.fullScreenControls, self.backKey ]) {
        [self.view addSubview:view];
    }

    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self selector:@selector(detachPicture) name:UIApplicationDidEnterBackgroundNotification object:nil];
    [center addObserver:self selector:@selector(attachPicture) name:UIApplicationWillEnterForegroundNotification object:nil];
    [self playVideo:self.video];
}

- (YTPlayerControls *)controlsWithTheme:(YTTheme)theme {
    YTPlayerControls *controls = [[YTPlayerControls alloc] initWithTheme:theme];
    controls.menuView = self.view;
    __weak typeof(self) weakSelf = self;
    controls.wasUsed = ^{ [weakSelf keepBar]; };
    controls.toggleFullScreen = ^{ [weakSelf toggleFullScreen]; };
    return controls;
}

- (BOOL)isFullScreen {
    return self.prefersFullScreen || self.view.bounds.size.width > self.view.bounds.size.height;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self layOut];
    // YouTube's player brings its own controls.
    self.embedView.frame = self.pictureView.frame;
    self.controls.hidden = self.embedView != nil;
    if (self.embedView) self.fullScreenControls.hidden = YES;
}

- (void)layOut {
    CGFloat width = YTArtPixels(self.view.bounds.size.width), height = YTArtPixels(self.view.bounds.size.height);
    CGFloat barHeight = [YTPlayerControls height];
    BOOL fullScreen = [self isFullScreen];
    self.fullScreenControls.hidden = !fullScreen || self.barIsHidden;
    self.backKey.hidden = fullScreen && self.barIsHidden;
    self.backKey.theme = fullScreen ? YTThemeWithID(YTThemeDenim) : YTCurrentTheme();
    if (fullScreen) {
        self.backKey.frame = YTArtRect(16, 12, 28, 22);
        self.pictureView.frame = self.view.bounds;
        self.pictureView.coveredHeight = self.barIsHidden ? 0 : barHeight;
        self.fullScreenControls.frame = YTArtRect(0, height - barHeight, width, barHeight);
        return;
    }

    // The top 10 are behind the status bar.
    self.topBar.frame = YTArtRect(0, 0, width, 38);
    self.backKey.frame = YTArtRect(16, 13, 28, 20);
    CGFloat pictureHeight = floor(width * 9 / 16);
    self.pictureView.frame = YTArtRect(0, 38, width, pictureHeight);
    self.pictureView.coveredHeight = 0;
    CGFloat y = 38 + pictureHeight;
    self.controls.frame = YTArtRect(0, y, width, barHeight);
    y += barHeight + 6;
    CGFloat titleHeight = MIN(ceil([self.titleLabel sizeThatFits:CGSizeMake(YTPoints(width - 32), CGFLOAT_MAX)].height / 2), 32);
    self.titleLabel.frame = YTArtRect(16, y, width - 32, titleHeight);
    y += titleHeight + 4;
    self.detailsLabel.frame = YTArtRect(16, y, width - 32 - 152, 20);
    self.followKey.frame = YTArtRect(width - 16 - 148, y, 76, 22);
    self.keepKey.frame = YTArtRect(width - 16 - 66, y, 66, 22);
    y += 28;
    self.line.frame = YTArtRect(16, y, width - 32, 1);
    self.nextLabel.frame = YTArtRect(16, y + 5, width - 32, 16);
    y += 24;
    self.grid.frame = self.logView.frame = YTArtRect(0, y, width, height - y);
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    BOOL showsLog = YTSetting(YTShowLogKey);
    self.logView.hidden = !showsLog;
    self.grid.hidden = showsLog;
    self.nextLabel.text = showsLog ? @"What is going on" : @"Next, probably";
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    // Now and not in dealloc, which a waiting request to hide the bar would delay.
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    [self.playback stop];
    self.playback = nil;
    [self.embedView removeFromSuperview];
    self.embedView = nil;
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return YTCurrentTheme().isDark ? UIStatusBarStyleLightContent : UIStatusBarStyleDefault;
}

- (BOOL)prefersStatusBarHidden {
    return [self isFullScreen];
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    if (size.width > size.height) self.prefersFullScreen = NO; // Turning back shows the details again.
    [coordinator animateAlongsideTransition:nil completion:^(id<UIViewControllerTransitionCoordinatorContext> context) {
        [self setNeedsStatusBarAppearanceUpdate];
        [self keepBar];
    }];
}

#pragma mark - Full screen

- (void)goBack {
    if (self.prefersFullScreen) {
        [self toggleFullScreen];
    } else {
        [self.navigationController popViewControllerAnimated:NO];
    }
}

- (void)toggleFullScreen {
    // In landscape there is nothing else to show, so the key has no effect there.
    self.prefersFullScreen = !self.prefersFullScreen && self.view.bounds.size.height > self.view.bounds.size.width;
    [self setNeedsStatusBarAppearanceUpdate];
    [self keepBar];
}

- (void)didTapPicture {
    if (![self isFullScreen]) return [self.playback togglePlaying];
    if (self.barIsHidden) return [self keepBar];
    [self hideBar];
}

/// Shows the full-screen bar, and hides it later.
- (void)keepBar {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(hideBarIfPlaying) object:nil];
    self.barIsHidden = NO;
    [self.view setNeedsLayout];
    if ([self isFullScreen]) [self performSelector:@selector(hideBarIfPlaying) withObject:nil afterDelay:BarTime];
}

- (void)hideBarIfPlaying {
    if (self.playback.playing) {
        [self hideBar];
    } else {
        [self keepBar];
    }
}

- (void)hideBar {
    if (self.embedView) return; // The back key stays, because a tap would not reach us.
    self.barIsHidden = YES;
    [self.view setNeedsLayout];
}

#pragma mark - Playing

- (void)playVideo:(YTVideo *)video {
    [self.playback stop];
    [self.embedView removeFromSuperview];
    self.embedView = nil;
    self.video = video;
    self.failure = nil;
    self.logView.text = nil;
    self.pictureView.subtitle = nil;
    self.playback = [[YTPlayback alloc] initWithVideo:video delegate:self];
    self.controls.playback = self.fullScreenControls.playback = self.playback;
    self.pictureView.player = self.playback.player;
    [self showDetails];
    [self.grid loadRequest:YTRelatedVideosRequest(video.videoID)];
    [self.playback start];
    [self playbackDidChange:self.playback];
    [self keepBar];
}

// iOS pauses a player whose picture is on a screen that has gone away. Without its picture it plays on.

- (void)detachPicture {
    self.pictureView.player = nil;
}

- (void)attachPicture {
    self.pictureView.player = self.playback.player;
}

- (void)playbackDidLoad:(YTPlayback *)playback {
    [self showDetails];
    [self playbackDidChange:playback];
}

- (void)playbackDidChange:(YTPlayback *)playback {
    if (playback != self.playback) return;
    if (playback.waiting) self.failure = nil; // It tries again.
    [self.controls refresh];
    [self.fullScreenControls refresh];
    if (self.failure) {
        [self.pictureView showFailure:self.failure];
    } else {
        [self.pictureView showWaiting:playback.waiting];
    }
}

- (void)playback:(YTPlayback *)playback didFailWithError:(NSError *)error {
    self.failure = error.localizedDescription ?: @"No reason given.";
    [self playbackDidChange:playback];
    if (self.embedView) return;
    self.embedView = [[YTEmbedView alloc] init];
    __weak typeof(self) weakSelf = self;
    self.embedView.log = ^(NSString *line) {
        NSLog(@"OT %@", line);
        if (weakSelf.playback) [weakSelf playback:weakSelf.playback log:line];
    };
    [self.view insertSubview:self.embedView aboveSubview:self.pictureView];
    [self.embedView loadVideo:self.video.videoID at:playback.position];
    [self keepBar];
}

- (void)playbackDidEnd:(YTPlayback *)playback {
    [self playbackDidChange:playback];
    [self keepBar];
}

- (void)playback:(YTPlayback *)playback showSubtitle:(NSString *)text {
    self.pictureView.subtitle = text;
}

- (void)playback:(YTPlayback *)playback log:(NSString *)line {
    self.logView.text = [self.logView.text stringByAppendingFormat:@"%@\n", line];
}

#pragma mark - Details

- (void)showDetails {
    YTVideo *video = self.video;
    self.titleLabel.text = video.title;
    self.detailsLabel.text = video.details ? [NSString stringWithFormat:@"%@ · %@", video.channel ?: @"", video.details] : video.channel;
    BOOL kept = [YTSharedLibrary() isInWatchLater:video.videoID];
    self.keepKey.title = kept ? @"Kept" : @"Keep";
    self.keepKey.prominent = !kept;
    self.followKey.hidden = !video.channelID;
    self.followKey.title = video.channelID && [YTSharedLibrary() isSubscribedTo:video.channelID] ? @"Following" : @"Follow";
    [self.view setNeedsLayout];
}

- (void)toggleKept {
    BOOL kept = [YTSharedLibrary() isInWatchLater:self.video.videoID];
    [YTSharedLibrary() setVideo:self.video inWatchLater:!kept];
    [self showDetails];
}

- (void)toggleFollowed {
    BOOL followed = [YTSharedLibrary() isSubscribedTo:self.video.channelID];
    [YTSharedLibrary() setSubscribed:!followed toChannel:self.video.channelID name:self.video.channel];
    [self showDetails];
}

@end
