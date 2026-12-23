#import "YTWatchViewController.h"

#import "YTEmbedPlayback.h"
#import "YTForYou.h"
#import "YTInnerTube.h"
#import "YTKey.h"
#import "YTLabel.h"
#import "YTLibrary.h"
#import "YTPictureView.h"
#import "YTPlayback.h"
#import "YTPlayerControls.h"
#import "YTSettings.h"
#import "YTStreamPlayback.h"
#import "YTVideo.h"
#import "YTVideoGrid.h"

@interface YTWatchViewController () <YTPlaybackDelegate>
@property (nonatomic, strong) YTVideo *video;
@property (nonatomic, strong) YTPlayback *playback;
@property (nonatomic, strong) UIView *statusBar;
@property (nonatomic, strong) YTKey *backKey, *minimiseKey;
@property (nonatomic, strong) YTPictureView *pictureView;
/// One in the user's theme, and a dark one below the large picture.
@property (nonatomic, strong) YTPlayerControls *controls, *darkControls;
@property (nonatomic, strong) YTLabel *titleLabel, *detailsLabel, *nextLabel;
@property (nonatomic, strong) YTKey *keepKey, *followKey;
@property (nonatomic, strong) UIView *line;
@property (nonatomic, strong) YTVideoGrid *grid;
@property (nonatomic, strong) UITextView *logView;
/// What the small player has below its picture.
@property (nonatomic, strong) UIView *miniBar;
@property (nonatomic, strong) YTKey *miniPlayKey, *openKey, *closeKey;
@property (nonatomic, strong) YTLabel *miniTitleLabel;
@end

@implementation YTWatchViewController

+ (CGSize)miniSize {
    // YouTube wants its player to be at least 200 points high.
    return CGSizeMake(YTPoints(180), YTPoints(128));
}

#pragma mark - Views

- (void)viewDidLoad {
    [super viewDidLoad];
    YTTheme theme = YTCurrentTheme();
    self.view.backgroundColor = YTUIColor(theme.background);

    self.statusBar = [[UIView alloc] init];
    self.statusBar.backgroundColor = YTUIColor(theme.bar);
    self.pictureView = [[YTPictureView alloc] init];
    // YouTube's player keeps its touches to itself.
    [self.pictureView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(didTapPicture)]];
    self.controls = [self controlsWithTheme:theme];
    self.darkControls = [self controlsWithTheme:YTThemeWithID(YTThemeDenim)];
    self.backKey = [YTKey keyWithIcon:YTIconBack name:@"Back" target:self action:@selector(didTapClose)];
    self.minimiseKey = [YTKey keyWithIcon:YTIconMinimise name:@"Small player" target:self action:@selector(minimise)];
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
    self.grid.inList = YES;
    self.grid.select = ^(YTVideo *video) { [weakSelf playVideo:video]; };
    self.grid.hold = ^(YTVideo *video) { YTShowVideoMenu(video, weakSelf.view); };

    self.logView = [[UITextView alloc] init];
    self.logView.editable = NO;
    self.logView.font = [UIFont fontWithName:@"Menlo" size:11];
    self.logView.textColor = YTUIColor(theme.text);
    self.logView.backgroundColor = YTUIColor(theme.background);

    self.miniBar = [[UIView alloc] init];
    self.miniBar.backgroundColor = YTUIColor(theme.bar);
    self.miniPlayKey = [YTKey keyWithIcon:YTIconPause name:@"Pause" target:self action:@selector(togglePlaying)];
    self.openKey = [YTKey keyWithIcon:YTIconExpand name:@"Open" target:self action:@selector(open)];
    self.closeKey = [YTKey keyWithIcon:YTIconClose name:@"Close" target:self action:@selector(didTapClose)];
    self.miniTitleLabel = [YTLabel labelWithFont:YTSmallQuietFont() color:theme.text];
    self.miniTitleLabel.numberOfLines = 2;
    for (UIView *view in @[ self.miniPlayKey, self.openKey, self.closeKey, self.miniTitleLabel ]) [self.miniBar addSubview:view];

    for (UIView *view in @[ self.statusBar, self.controls, self.titleLabel, self.detailsLabel, self.keepKey, self.followKey, self.line,
                            self.nextLabel, self.grid, self.logView, self.pictureView, self.darkControls, self.backKey,
                            self.minimiseKey, self.miniBar ]) {
        [self.view addSubview:view];
    }
}

- (YTPlayerControls *)controlsWithTheme:(YTTheme)theme {
    YTPlayerControls *controls = [[YTPlayerControls alloc] initWithTheme:theme];
    __weak typeof(self) weakSelf = self;
    controls.menuView = self.view;
    controls.toggleExpanded = ^{ weakSelf.layout = weakSelf.layout == YTWatchExpanded ? YTWatchDetails : YTWatchExpanded; };
    return controls;
}

- (void)setLayout:(YTWatchLayout)layout {
    if (layout == _layout) return;
    _layout = layout;
    [self.view setNeedsLayout];
    self.layoutDidChange();
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat width = YTArtPixels(self.view.bounds.size.width), height = YTArtPixels(self.view.bounds.size.height);
    BOOL expanded = self.layout == YTWatchExpanded, mini = self.layout == YTWatchMini, details = self.layout == YTWatchDetails;
    BOOL showsLog = YTSetting(YTShowLogKey);
    YTTheme theme = expanded ? YTThemeWithID(YTThemeDenim) : YTCurrentTheme();
    self.view.backgroundColor = expanded ? [UIColor blackColor] : YTUIColor(mini ? theme.line : theme.background);
    self.titleLabel.textColor = YTUIColor(theme.text);
    self.titleLabel.numberOfLines = expanded ? 1 : 2;
    self.titleLabel.hidden = mini;
    self.miniBar.hidden = !mini;
    self.controls.hidden = !details;
    self.darkControls.hidden = !expanded;
    self.darkControls.expanded = expanded;
    for (UIView *view in @[ self.statusBar, self.backKey, self.minimiseKey, self.detailsLabel, self.keepKey, self.line, self.nextLabel ]) {
        view.hidden = !details;
    }
    self.followKey.hidden = !details || !self.video.channelID;
    self.grid.hidden = !details || showsLog;
    self.logView.hidden = !details || !showsLog;
    self.nextLabel.text = showsLog ? @"What is going on" : @"Next, probably";

    if (mini) {
        [self layOutMiniWithWidth:width height:height];
    } else if (expanded) {
        [self layOutExpandedWithWidth:width height:height];
    } else {
        [self layOutDetailsWithWidth:width height:height];
    }
}

- (void)layOutMiniWithWidth:(CGFloat)width height:(CGFloat)height {
    // One pixel of the background stays visible around everything.
    CGFloat pictureHeight = 100, y = pictureHeight + 2;
    self.pictureView.frame = YTArtRect(1, 1, width - 2, pictureHeight);
    self.miniBar.frame = YTArtRect(1, y, width - 2, height - y - 1);
    self.miniPlayKey.frame = YTArtRect(3, 2, 26, 21);
    self.miniTitleLabel.frame = YTArtRect(33, 2, width - 2 - 33 - 62, 20);
    self.openKey.frame = YTArtRect(width - 2 - 58, 2, 26, 21);
    self.closeKey.frame = YTArtRect(width - 2 - 29, 2, 26, 21);
}

- (void)layOutExpandedWithWidth:(CGFloat)width height:(CGFloat)height {
    // In landscape, title, picture and bar are together exactly as high as the screen.
    CGFloat pictureHeight = floor(width * 9 / 16), barHeight = [YTPlayerControls height];
    self.titleLabel.frame = YTArtRect(16, 12, width - 32, 16);
    self.pictureView.frame = YTArtRect(0, floor((height - barHeight - pictureHeight + 40) / 2), width, pictureHeight);
    self.darkControls.frame = YTArtRect(0, height - barHeight, width, barHeight);
}

/// Everything about the video, with the next ones below it, or beside it in landscape.
- (void)layOutDetailsWithWidth:(CGFloat)width height:(CGFloat)height {
    CGFloat statusHeight = 10;
    BOOL landscape = width > height;
    CGFloat left = landscape ? 320 : width, margin = landscape ? 8 : 16;
    self.statusBar.frame = YTArtRect(0, 0, width, statusHeight);
    CGFloat y = statusHeight, pictureHeight = floor(left * 9 / 16), barHeight = [YTPlayerControls height];
    self.pictureView.frame = YTArtRect(0, y, left, pictureHeight);
    y += pictureHeight;
    self.controls.frame = YTArtRect(0, y, left, barHeight);
    y += barHeight + 6;
    self.backKey.frame = YTArtRect(margin, y, 28, 22);
    self.minimiseKey.frame = YTArtRect(margin + 34, y, 28, 22);
    CGFloat titleLeft = margin + 72, titleWidth = left - margin - titleLeft;
    CGFloat titleHeight = ceil([self.titleLabel sizeThatFits:CGSizeMake(YTPoints(titleWidth), CGFLOAT_MAX)].height / 2);
    titleHeight = MIN(MAX(titleHeight, 22), 32);
    self.titleLabel.frame = YTArtRect(titleLeft, y, titleWidth, titleHeight);
    y += titleHeight + 4;
    self.detailsLabel.frame = YTArtRect(margin, y, left - 2 * margin - 152, 20);
    self.followKey.frame = YTArtRect(left - margin - 148, y, 76, 22);
    self.keepKey.frame = YTArtRect(left - margin - 66, y, 66, 22);
    if (landscape) {
        self.line.frame = YTArtRect(left, statusHeight, 1, height - statusHeight);
        self.nextLabel.frame = YTArtRect(left + 9, statusHeight + 5, width - left - 17, 16);
        y = statusHeight + 24;
        left += 1;
    } else {
        y += 28;
        self.line.frame = YTArtRect(margin, y, width - 2 * margin, 1);
        self.nextLabel.frame = YTArtRect(margin, y + 5, width - 2 * margin, 16);
        y += 24;
        left = 0;
    }
    self.grid.frame = self.logView.frame = YTArtRect(left, y, width - left, height - y);
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return YTCurrentTheme().isDark ? UIStatusBarStyleLightContent : UIStatusBarStyleDefault;
}

- (BOOL)prefersStatusBarHidden {
    return self.layout == YTWatchExpanded;
}

- (void)minimise {
    self.layout = YTWatchMini;
}

- (void)open {
    self.layout = YTWatchDetails;
}

- (void)didTapClose {
    self.close();
}

- (void)didTapPicture {
    if (self.layout == YTWatchMini) return [self open];
    if (self.playback.usesOurControls) [self togglePlaying];
}

- (void)togglePlaying {
    [self.playback togglePlaying];
}

#pragma mark - Playing

- (void)playVideo:(YTVideo *)video {
    // Tapping the video that is playing in the small player only opens it.
    if (self.playback && !self.playback.failure && [video.videoID isEqualToString:self.video.videoID]) return;
    [self.playback stop];
    self.video = video;
    self.logView.text = nil;
    [self showDetails];
    [self.grid loadRequest:YTRelatedVideosRequest(video.videoID)];
    [self startPlayback:[[YTStreamPlayback alloc] initWithVideo:video delegate:self]];
}

- (void)startPlayback:(YTPlayback *)playback {
    self.playback = playback;
    self.controls.playback = self.darkControls.playback = playback;
    self.pictureView.playerView = playback.view;
    [playback start];
    [self playbackDidChange:playback];
}

- (void)stop {
    [self.playback stop];
    self.playback = nil;
}

- (void)playbackDidLoad:(YTPlayback *)playback {
    if (playback == self.playback) [self showDetails];
}

- (void)playbackDidChange:(YTPlayback *)playback {
    if (playback != self.playback) return;
    if (playback.failure && [playback isKindOfClass:[YTStreamPlayback class]]) {
        // We ask for the streams once. If YouTube does not give them, its own player shows the video.
        [playback stop];
        return [self startPlayback:[[YTEmbedPlayback alloc] initWithVideo:self.video delegate:self]];
    }
    [self.controls refresh];
    [self.darkControls refresh];
    [self.pictureView showLoading:playback.loading failure:playback.failure];
    self.miniPlayKey.icon = playback.playing ? YTIconPause : YTIconPlay;
    self.miniPlayKey.accessibilityLabel = playback.playing ? @"Pause" : @"Play";
    self.miniPlayKey.hidden = !playback.usesOurControls;
}

- (void)playback:(YTPlayback *)playback log:(NSString *)line {
    self.logView.text = [self.logView.text stringByAppendingFormat:@"%@\n", line];
}

#pragma mark - Details

- (void)showDetails {
    YTVideo *video = self.video;
    self.titleLabel.text = self.miniTitleLabel.text = video.title;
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
