#import "YTWatchViewController.h"

#import <AVKit/AVKit.h>

#import "YTChannelViewController.h"
#import "YTInnerTube.h"
#import "YTLibrary.h"
#import "YTMenu.h"
#import "YTPlayback.h"
#import "YTPlayerInfo.h"
#import "YTSettings.h"
#import "YTVideo.h"
#import "YTVideoListViewController.h"

@interface YTWatchViewController () <YTPlaybackDelegate>
@property (nonatomic, copy) NSArray<YTVideo *> *videos;
@property (nonatomic) NSUInteger index;
@property (nonatomic, strong) YTPlayback *playback;
@property (nonatomic, strong) AVPlayerViewController *playerController;
@property (nonatomic, strong) NSLayoutConstraint *portraitPlayerShape;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UIStackView *detailsView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *messageLabel;
@property (nonatomic, strong) UIButton *channelButton;
@property (nonatomic, strong) UIButton *subscribeButton;
@property (nonatomic, strong) UIButton *watchLaterButton;
@property (nonatomic, strong) YTVideoListViewController *relatedList;
@property (nonatomic, strong) UITextView *logView;
@property (nonatomic) BOOL showsLog;
@end

@implementation YTWatchViewController

- (instancetype)initWithVideos:(NSArray<YTVideo *> *)videos startingAt:(NSUInteger)index {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _videos = [videos copy];
        _index = index;
        self.hidesBottomBarWhenPushed = YES;
    }
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [_playback stop];
}

#pragma mark - Views

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = YTBackgroundColor();
    self.navigationItem.rightBarButtonItems = @[
        [self barItem:@"Log" action:@selector(toggleLog)],
        [self barItem:@"Subtitles" action:@selector(chooseSubtitles:)],
        [self barItem:@"Speed" action:@selector(chooseSpeed:)],
        [self barItem:@"Quality" action:@selector(chooseQuality:)],
    ];
    [self makePlayer];
    [self makeDetails];
    [self makeRelatedList];

    self.logView = [[UITextView alloc] init];
    self.logView.editable = NO;
    self.logView.font = [UIFont fontWithName:@"Menlo" size:11];
    self.logView.textColor = YTTextColor();
    self.logView.backgroundColor = YTBackgroundColor();

    UIView *playerView = self.playerController.view;
    UIStackView *stack = [[UIStackView alloc]
        initWithArrangedSubviews:@[ playerView, self.detailsView, self.relatedList.view, self.logView ]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:self.topLayoutGuide.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
    ]];
    self.portraitPlayerShape = [playerView.heightAnchor constraintEqualToAnchor:playerView.widthAnchor multiplier:9.0 / 16];
    [self.playerController didMoveToParentViewController:self];
    [self.relatedList didMoveToParentViewController:self];

    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self selector:@selector(detachPicture) name:UIApplicationDidEnterBackgroundNotification object:nil];
    [center addObserver:self selector:@selector(attachPicture) name:UIApplicationWillEnterForegroundNotification object:nil];
}

- (UIBarButtonItem *)barItem:(NSString *)title action:(SEL)action {
    return [[UIBarButtonItem alloc] initWithTitle:title style:UIBarButtonItemStylePlain target:self action:action];
}

- (void)makePlayer {
    self.playerController = [[AVPlayerViewController alloc] init];
    [self addChildViewController:self.playerController];

    self.subtitleLabel = [[UILabel alloc] init];
    self.subtitleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.subtitleLabel.textColor = [UIColor whiteColor];
    self.subtitleLabel.backgroundColor = [UIColor colorWithWhite:0 alpha:0.7];
    self.subtitleLabel.textAlignment = NSTextAlignmentCenter;
    self.subtitleLabel.numberOfLines = 0;
    self.subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *overlay = self.playerController.contentOverlayView;
    [overlay addSubview:self.subtitleLabel];
    [NSLayoutConstraint activateConstraints:@[
        [self.subtitleLabel.centerXAnchor constraintEqualToAnchor:overlay.centerXAnchor],
        [self.subtitleLabel.widthAnchor constraintLessThanOrEqualToAnchor:overlay.widthAnchor multiplier:0.8],
        [self.subtitleLabel.bottomAnchor constraintEqualToAnchor:overlay.bottomAnchor constant:-56],
    ]];
}

- (UIButton *)buttonWithAction:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.titleLabel.font = [UIFont systemFontOfSize:16];
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (void)makeDetails {
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.font = [UIFont systemFontOfSize:20];
    self.titleLabel.textColor = YTTextColor();
    self.titleLabel.numberOfLines = 2;

    self.messageLabel = [[UILabel alloc] init];
    self.messageLabel.font = [UIFont systemFontOfSize:14];
    self.messageLabel.textColor = YTSecondaryTextColor();
    self.messageLabel.numberOfLines = 3;

    self.channelButton = [self buttonWithAction:@selector(openChannel)];
    self.subscribeButton = [self buttonWithAction:@selector(toggleSubscription)];
    self.watchLaterButton = [self buttonWithAction:@selector(toggleWatchLater)];
    UIStackView *buttons = [[UIStackView alloc]
        initWithArrangedSubviews:@[ self.channelButton, self.subscribeButton, self.watchLaterButton, [[UIView alloc] init] ]];
    buttons.spacing = 24;

    self.detailsView = [[UIStackView alloc] initWithArrangedSubviews:@[ self.titleLabel, self.messageLabel, buttons ]];
    self.detailsView.axis = UILayoutConstraintAxisVertical;
    self.detailsView.spacing = 8;
    self.detailsView.layoutMargins = UIEdgeInsetsMake(12, 16, 4, 16);
    self.detailsView.layoutMarginsRelativeArrangement = YES;
    // The list or log below takes the rest of the space, not the details.
    [self.detailsView setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
}

- (void)makeRelatedList {
    self.relatedList = [[YTVideoListViewController alloc] init];
    [self addChildViewController:self.relatedList];
    __weak typeof(self) weakSelf = self;
    self.relatedList.selectVideo = ^(YTVideo *video) {
        weakSelf.videos = @[ video ];
        weakSelf.index = 0;
        [weakSelf playCurrentVideo];
    };
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self arrangeForSize:self.view.bounds.size];
    if (!self.playback) [self playCurrentVideo];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    // Under another screen, or closed. The player's own full screen does not count.
    // Coming back plays on from the position in the history.
    if (self.navigationController.topViewController == self) return;
    self.playerController.player = nil;
    [self.playback stop];
    self.playback = nil;
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    [self arrangeForSize:size];
}

- (void)arrangeForSize:(CGSize)size {
    BOOL landscape = size.width > size.height;
    // Turned off first, so that it never competes with a player that fills the screen.
    self.portraitPlayerShape.active = NO;
    self.detailsView.hidden = landscape;
    self.relatedList.view.hidden = landscape || self.showsLog;
    self.logView.hidden = landscape || !self.showsLog;
    self.portraitPlayerShape.active = !landscape;
}

- (void)toggleLog {
    self.showsLog = !self.showsLog;
    [self arrangeForSize:self.view.bounds.size];
}

#pragma mark - Playing

- (YTVideo *)video {
    return self.videos[self.index];
}

- (void)playCurrentVideo {
    [self.playback stop];
    self.logView.text = nil;
    self.subtitleLabel.text = nil;
    self.messageLabel.text = self.video.details;
    self.playback = [[YTPlayback alloc] initWithVideo:self.video delegate:self];
    self.playerController.player = self.playback.player;
    [self showDetails];
    [self.relatedList loadRequest:YTRelatedVideosRequest(self.video.videoID)];
    [self.playback start];
}

// iOS pauses a player whose picture is on a screen that has gone away. Without its picture it plays on.

- (void)detachPicture {
    self.playerController.player = nil;
}

- (void)attachPicture {
    self.playerController.player = self.playback.player;
}

- (void)playbackDidLoad:(YTPlayback *)playback {
    [self showDetails];
}

- (void)playback:(YTPlayback *)playback didFailWithError:(NSError *)error {
    self.messageLabel.text = [@"Cannot play this video. " stringByAppendingString:error.localizedDescription ?: @""];
}

- (void)playbackDidEnd:(YTPlayback *)playback {
    if (self.index + 1 >= self.videos.count) return;
    self.index++;
    [self playCurrentVideo];
}

- (void)playback:(YTPlayback *)playback showSubtitle:(NSString *)text {
    self.subtitleLabel.text = text;
}

- (void)playback:(YTPlayback *)playback log:(NSString *)line {
    self.logView.text = [self.logView.text stringByAppendingFormat:@"%@\n", line];
}

#pragma mark - Details

- (void)showDetails {
    self.titleLabel.text = self.video.title;
    [self.channelButton setTitle:self.video.channel forState:UIControlStateNormal];
    self.channelButton.hidden = self.subscribeButton.hidden = !self.video.channelID;
    if (self.video.channelID) {
        BOOL subscribed = [YTSharedLibrary() isSubscribedTo:self.video.channelID];
        [self.subscribeButton setTitle:subscribed ? @"Unsubscribe" : @"Subscribe" forState:UIControlStateNormal];
    }
    BOOL saved = [YTSharedLibrary() isInWatchLater:self.video.videoID];
    [self.watchLaterButton setTitle:saved ? @"✓ Watch later" : @"Watch later" forState:UIControlStateNormal];
}

- (void)openChannel {
    UIViewController *channel = [[YTChannelViewController alloc] initWithChannelID:self.video.channelID name:self.video.channel];
    [self.navigationController pushViewController:channel animated:YES];
}

- (void)toggleSubscription {
    BOOL subscribed = [YTSharedLibrary() isSubscribedTo:self.video.channelID];
    [YTSharedLibrary() setSubscribed:!subscribed toChannel:self.video.channelID name:self.video.channel];
    [self showDetails];
}

- (void)toggleWatchLater {
    BOOL saved = [YTSharedLibrary() isInWatchLater:self.video.videoID];
    [YTSharedLibrary() setVideo:self.video inWatchLater:!saved];
    [self showDetails];
}

#pragma mark - Menus

- (void)chooseQuality:(UIBarButtonItem *)item {
    YTPlayback *playback = self.playback;
    NSArray<NSNumber *> *qualities = [@[ @0 ] arrayByAddingObjectsFromArray:playback.qualities ?: @[]];
    NSMutableArray<NSString *> *titles = [NSMutableArray array];
    for (NSNumber *quality in qualities) [titles addObject:quality.integerValue ? [NSString stringWithFormat:@"%@p", quality] : @"Auto"];
    YTShowMenu(self, item, titles, [qualities indexOfObject:@(playback.quality)],
               ^(NSUInteger index) { playback.quality = qualities[index].integerValue; });
}

- (void)chooseSpeed:(UIBarButtonItem *)item {
    YTPlayback *playback = self.playback;
    NSArray<NSNumber *> *speeds = @[ @0.75, @1, @1.25, @1.5, @2 ];
    NSArray<NSString *> *titles = @[ @"0.75×", @"Normal", @"1.25×", @"1.5×", @"2×" ];
    YTShowMenu(self, item, titles, [speeds indexOfObject:@(playback.speed)],
               ^(NSUInteger index) { playback.speed = speeds[index].floatValue; });
}

- (void)chooseSubtitles:(UIBarButtonItem *)item {
    YTPlayback *playback = self.playback;
    NSArray<YTCaptionTrack *> *tracks = playback.captionTracks ?: @[];
    NSArray<NSString *> *titles = [@[ tracks.count ? @"Off" : @"None for this video" ]
        arrayByAddingObjectsFromArray:[tracks valueForKey:@"name"]];
    NSUInteger selected = playback.captionTrack ? [tracks indexOfObject:playback.captionTrack] + 1 : 0;
    YTShowMenu(self, item, titles, selected,
               ^(NSUInteger index) { playback.captionTrack = index ? tracks[index - 1] : nil; });
}

@end
