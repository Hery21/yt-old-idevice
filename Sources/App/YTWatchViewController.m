#import "YTWatchViewController.h"

#import <AVKit/AVKit.h>

#import "YTStreamLoader.h"
#import "YTVideo.h"

/// An error without its user info, which can hold stream URLs and with them the user's IP address.
static NSString *Describe(NSError *error) {
    NSError *cause = error.userInfo[NSUnderlyingErrorKey];
    NSString *line = [NSString stringWithFormat:@"%@ (%@ %ld)", error.localizedDescription, error.domain, (long)error.code];
    return cause ? [line stringByAppendingFormat:@", caused by %@", Describe(cause)] : line;
}

@interface YTWatchViewController ()
@property (nonatomic, strong) YTVideo *video;
@property (nonatomic, strong) AVPlayerViewController *playerController;
@property (nonatomic, strong) NSLayoutConstraint *portraitPlayerShape;
@property (nonatomic, strong) UIStackView *detailsView;
@property (nonatomic, strong) UISegmentedControl *qualityControl;
@property (nonatomic, strong) UITextView *logView;
@property (nonatomic, strong) YTStreamLoader *loader;
@property (nonatomic, strong) id timeObserver;
@end

@implementation YTWatchViewController

- (instancetype)initWithVideo:(YTVideo *)video {
    self = [super initWithNibName:nil bundle:nil];
    if (self) _video = video;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Log"
                                                                             style:UIBarButtonItemStylePlain
                                                                            target:self
                                                                            action:@selector(toggleLog)];
    [self addPlayer];
    [self addDetails];

    // Invisible rather than hidden, so that it always fills the space below the details.
    self.logView = [[UITextView alloc] init];
    self.logView.editable = NO;
    self.logView.font = [UIFont fontWithName:@"Menlo" size:11];
    self.logView.alpha = 0;

    UIView *playerView = self.playerController.view;
    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[ playerView, self.detailsView, self.logView ]];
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

    [self play];
}

- (void)addDetails {
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.font = [UIFont systemFontOfSize:20];
    titleLabel.numberOfLines = 0;
    titleLabel.text = self.video.title;

    UILabel *channelLabel = [[UILabel alloc] init];
    channelLabel.font = [UIFont systemFontOfSize:15];
    channelLabel.textColor = [UIColor grayColor];
    channelLabel.text = [@[ self.video.channel ?: @"", self.video.details ?: @"" ] componentsJoinedByString:@"\n"];
    channelLabel.numberOfLines = 0;

    self.qualityControl = [[UISegmentedControl alloc] initWithItems:@[ @"720", @"1080" ]];
    self.qualityControl.selectedSegmentIndex = 0;
    [self.qualityControl addTarget:self action:@selector(play) forControlEvents:UIControlEventValueChanged];

    self.detailsView = [[UIStackView alloc] initWithArrangedSubviews:@[ titleLabel, channelLabel, self.qualityControl ]];
    self.detailsView.axis = UILayoutConstraintAxisVertical;
    self.detailsView.spacing = 12;
    self.detailsView.layoutMargins = UIEdgeInsetsMake(16, 16, 16, 16);
    self.detailsView.layoutMarginsRelativeArrangement = YES;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self arrangeForSize:self.view.bounds.size];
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
    self.logView.hidden = landscape;
    self.portraitPlayerShape.active = !landscape;
}

- (void)toggleLog {
    self.logView.alpha = 1 - self.logView.alpha;
}

- (void)addPlayer {
    AVPlayer *player = [[AVPlayer alloc] init];
    self.playerController = [[AVPlayerViewController alloc] init];
    self.playerController.player = player;
    [self addChildViewController:self.playerController];

    [player addObserver:self forKeyPath:@"currentItem.status" options:0 context:NULL];
    [player addObserver:self forKeyPath:@"currentItem.presentationSize" options:0 context:NULL];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(itemDidLogError:)
                                                 name:AVPlayerItemNewErrorLogEntryNotification
                                               object:nil];
    __weak typeof(self) weakSelf = self;
    self.timeObserver = [player addPeriodicTimeObserverForInterval:CMTimeMake(10, 1)
                                                             queue:dispatch_get_main_queue()
                                                        usingBlock:^(CMTime time) { [weakSelf logProgress]; }];
}

- (void)dealloc {
    AVPlayer *player = self.playerController.player;
    [player pause];
    [player removeTimeObserver:self.timeObserver];
    [player removeObserver:self forKeyPath:@"currentItem.status"];
    [player removeObserver:self forKeyPath:@"currentItem.presentationSize"];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)play {
    AVPlayer *player = self.playerController.player;
    [player replaceCurrentItemWithPlayerItem:nil];
    NSInteger maxHeight = [self.qualityControl titleForSegmentAtIndex:(NSUInteger)self.qualityControl.selectedSegmentIndex].integerValue;
    self.logView.text = nil;
    [self log:[NSString stringWithFormat:@"iOS %@, video %@, up to %ldp", [UIDevice currentDevice].systemVersion,
                                         self.video.videoID, (long)maxHeight]];

    YTStreamLoader *loader = [[YTStreamLoader alloc] init];
    __weak typeof(self) weakSelf = self;
    __weak YTStreamLoader *weakLoader = loader;
    // A loader that was replaced, because the quality changed meanwhile, is ignored.
    loader.log = ^(NSString *line) {
        if (weakLoader == weakSelf.loader) [weakSelf log:line];
    };
    self.loader = loader;
    [loader loadVideo:self.video.videoID completion:^(YTPlayerInfo *info, NSError *error) {
        if (!weakLoader || weakLoader != weakSelf.loader) return;
        if (!info) return [weakSelf log:[NSString stringWithFormat:@"FAILED: %@", Describe(error)]];
        NSInteger quality = [weakLoader.qualities containsObject:@(maxHeight)] ? maxHeight : 0;
        [player replaceCurrentItemWithPlayerItem:[AVPlayerItem playerItemWithAsset:[weakLoader assetWithQuality:quality]]];
        [player play];
    }];
}

#pragma mark - Log

- (void)log:(NSString *)line {
    // One entry per line, each with a prefix, so that `idevicesyslog -m "OT "` shows them all.
    for (NSString *part in [line componentsSeparatedByString:@"\n"]) NSLog(@"OT %@", part);
    self.logView.text = [self.logView.text stringByAppendingFormat:@"%@\n", line];
}

- (void)logProgress {
    AVPlayerItem *item = self.playerController.player.currentItem;
    AVPlayerItemAccessLogEvent *event = item.accessLog.events.lastObject;
    if (!event) return;
    [self log:[NSString stringWithFormat:@"%.0f s: %@, variant %.1f Mbps, network %.1f Mbps, dropped %ld frames, %ld stalls",
                                         CMTimeGetSeconds(item.currentTime), NSStringFromCGSize(item.presentationSize),
                                         event.indicatedBitrate / 1e6, event.observedBitrate / 1e6,
                                         (long)event.numberOfDroppedVideoFrames, (long)event.numberOfStalls]];
}

- (void)itemDidLogError:(NSNotification *)notification {
    AVPlayerItemErrorLogEvent *event = [[(AVPlayerItem *)notification.object errorLog] events].lastObject;
    [self log:[NSString stringWithFormat:@"Stream error %ld (%@): %@", (long)event.errorStatusCode, event.errorDomain,
                                         event.errorComment]];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
    // AVFoundation may report changes on a background thread.
    dispatch_async(dispatch_get_main_queue(), ^{
        AVPlayerItem *item = self.playerController.player.currentItem;
        if (!item) return;
        if ([keyPath hasSuffix:@"presentationSize"]) {
            [self log:[@"Picture size " stringByAppendingString:NSStringFromCGSize(item.presentationSize)]];
        } else if (item.status == AVPlayerItemStatusReadyToPlay) {
            [self log:@"Ready to play"];
        } else if (item.status == AVPlayerItemStatusFailed) {
            [self log:[NSString stringWithFormat:@"FAILED: %@", Describe(item.error)]];
        }
    });
}

@end
