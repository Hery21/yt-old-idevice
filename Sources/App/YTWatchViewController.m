#import "YTWatchViewController.h"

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

@interface YTWatchViewController () <YTPlaybackDelegate>
@property (nonatomic, strong) YTVideo *video;
@property (nonatomic, strong) YTPlayback *playback;
@property (nonatomic, strong) UIView *statusBar;
@property (nonatomic, strong) YTKey *backKey;
@property (nonatomic, strong) YTPictureView *pictureView;
/// One in the user's theme for portrait, and a dark one for landscape.
@property (nonatomic, strong) YTPlayerControls *controls, *darkControls;
@property (nonatomic, strong) YTLabel *titleLabel, *detailsLabel, *nextLabel;
@property (nonatomic, strong) YTKey *keepKey, *followKey;
@property (nonatomic, strong) UIView *line;
@property (nonatomic, strong) YTVideoGrid *grid;
@property (nonatomic, strong) UITextView *logView;
@end

@implementation YTWatchViewController

- (instancetype)initWithVideo:(YTVideo *)video {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _video = video;
    return self;
}

#pragma mark - Views

- (void)viewDidLoad {
    [super viewDidLoad];
    YTTheme theme = YTCurrentTheme();
    self.view.backgroundColor = YTUIColor(theme.background);

    self.statusBar = [[UIView alloc] init];
    self.statusBar.backgroundColor = YTUIColor(theme.bar);
    self.pictureView = [[YTPictureView alloc] init];
    self.controls = [self controlsWithTheme:theme];
    self.darkControls = [self controlsWithTheme:YTThemeWithID(YTThemeDenim)];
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

    for (UIView *view in @[ self.statusBar, self.controls, self.titleLabel, self.detailsLabel, self.keepKey, self.followKey, self.line,
                            self.nextLabel, self.grid, self.logView, self.pictureView, self.darkControls, self.backKey ]) {
        [self.view addSubview:view];
    }

    [self playVideo:self.video];
}

- (YTPlayerControls *)controlsWithTheme:(YTTheme)theme {
    YTPlayerControls *controls = [[YTPlayerControls alloc] initWithTheme:theme];
    controls.menuView = self.view;
    return controls;
}

- (BOOL)isLandscape {
    return self.view.bounds.size.width > self.view.bounds.size.height;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat width = YTArtPixels(self.view.bounds.size.width), height = YTArtPixels(self.view.bounds.size.height);
    CGFloat pictureHeight = floor(width * 9 / 16), barHeight = [YTPlayerControls height];
    BOOL landscape = [self isLandscape], showsLog = YTSetting(YTShowLogKey);
    YTTheme theme = landscape ? YTThemeWithID(YTThemeDenim) : YTCurrentTheme();
    self.view.backgroundColor = landscape ? [UIColor blackColor] : YTUIColor(theme.background);
    self.titleLabel.textColor = YTUIColor(theme.text);
    self.titleLabel.numberOfLines = landscape ? 1 : 2;
    self.backKey.theme = theme;
    self.controls.hidden = landscape || !self.playback.usesOurControls;
    self.darkControls.hidden = !landscape || !self.playback.usesOurControls;
    for (UIView *view in @[ self.statusBar, self.detailsLabel, self.keepKey, self.line, self.nextLabel ]) view.hidden = landscape;
    self.followKey.hidden = landscape || !self.video.channelID;
    self.grid.hidden = landscape || showsLog;
    self.logView.hidden = landscape || !showsLog;

    if (landscape) {
        // Back key, picture and bar are together exactly as high as an iPad's screen.
        CGFloat top = MAX(height - barHeight - pictureHeight, 0);
        self.backKey.frame = YTArtRect(16, 9, 28, 22);
        self.titleLabel.frame = YTArtRect(54, 11, width - 70, 16);
        self.pictureView.frame = YTArtRect(0, top, width, pictureHeight);
        self.darkControls.frame = YTArtRect(0, height - barHeight, width, barHeight);
        return;
    }
    self.statusBar.frame = YTArtRect(0, 0, width, 10);
    self.pictureView.frame = YTArtRect(0, 10, width, pictureHeight);
    CGFloat y = 10 + pictureHeight;
    self.controls.frame = YTArtRect(0, y, width, barHeight);
    y += (self.playback.usesOurControls ? barHeight : 0) + 6;
    self.backKey.frame = YTArtRect(16, y, 28, 22);
    CGFloat titleHeight = ceil([self.titleLabel sizeThatFits:CGSizeMake(YTPoints(width - 70), CGFLOAT_MAX)].height / 2);
    titleHeight = MIN(MAX(titleHeight, 22), 32);
    self.titleLabel.frame = YTArtRect(54, y, width - 70, titleHeight);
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
    self.nextLabel.text = YTSetting(YTShowLogKey) ? @"What is going on" : @"Next, probably";
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [self.playback stop];
    self.playback = nil;
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return YTCurrentTheme().isDark ? UIStatusBarStyleLightContent : UIStatusBarStyleDefault;
}

- (BOOL)prefersStatusBarHidden {
    return [self isLandscape];
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    [coordinator animateAlongsideTransition:nil completion:^(id<UIViewControllerTransitionCoordinatorContext> context) {
        [self setNeedsStatusBarAppearanceUpdate];
    }];
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:NO];
}

#pragma mark - Playing

- (void)playVideo:(YTVideo *)video {
    [self.playback stop];
    self.video = video;
    self.logView.text = nil;
    self.playback = [[YTPlayback alloc] initWithVideo:video delegate:self];
    self.controls.playback = self.darkControls.playback = self.playback;
    self.pictureView.playerView = self.playback.view;
    [self showDetails];
    [self.grid loadRequest:YTRelatedVideosRequest(video.videoID)];
    [self.playback start];
}

- (void)playbackDidLoad:(YTPlayback *)playback {
    if (playback == self.playback) [self showDetails];
}

- (void)playbackDidChange:(YTPlayback *)playback {
    if (playback != self.playback) return;
    [self.controls refresh];
    [self.darkControls refresh];
    [self.pictureView showLoading:playback.loading failure:playback.failure];
    if (!playback.usesOurControls) [self.view setNeedsLayout];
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
