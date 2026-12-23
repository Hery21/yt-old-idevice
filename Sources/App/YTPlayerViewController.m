#import "YTPlayerViewController.h"

#import <AVKit/AVKit.h>

#import "YTStreamLoader.h"
#import "YTVideoID.h"

// "Sintel" by the Blender Foundation (CC BY 3.0): H.264 up to 1080p at 24 fps.
static NSString *const FirstVideoID = @"eRsGyueVLvQ";

/// An error without its user info, which can hold stream URLs and with them the user's IP address.
static NSString *Describe(NSError *error) {
    NSError *cause = error.userInfo[NSUnderlyingErrorKey];
    NSString *line = [NSString stringWithFormat:@"%@ (%@ %ld)", error.localizedDescription, error.domain, (long)error.code];
    return cause ? [line stringByAppendingFormat:@", caused by %@", Describe(cause)] : line;
}

@interface YTPlayerViewController () <UITextFieldDelegate>
@property (nonatomic, copy) NSString *videoID;
@property (nonatomic, strong) UITextField *linkField;
@property (nonatomic, strong) AVPlayerViewController *playerController;
@property (nonatomic, strong) UISegmentedControl *qualityControl;
@property (nonatomic, strong) UITextView *logView;
@property (nonatomic, strong) YTStreamLoader *loader;
@property (nonatomic, strong) id timeObserver;
@end

@implementation YTPlayerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    [self addPlayer];

    self.linkField = [[UITextField alloc] init];
    self.linkField.borderStyle = UITextBorderStyleRoundedRect;
    self.linkField.placeholder = @"YouTube link or video ID";
    self.linkField.clearButtonMode = UITextFieldViewModeAlways;
    self.linkField.keyboardType = UIKeyboardTypeURL;
    self.linkField.returnKeyType = UIReturnKeyGo;
    self.linkField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.linkField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.linkField.delegate = self;

    self.qualityControl = [[UISegmentedControl alloc] initWithItems:@[ @"720", @"1080" ]];
    self.qualityControl.selectedSegmentIndex = 0;
    [self.qualityControl addTarget:self action:@selector(play) forControlEvents:UIControlEventValueChanged];

    self.logView = [[UITextView alloc] init];
    self.logView.editable = NO;
    self.logView.font = [UIFont fontWithName:@"Menlo" size:11];

    // The link field is on top, where the keyboard cannot cover it.
    UIStackView *stack = [[UIStackView alloc]
        initWithArrangedSubviews:@[ self.linkField, self.playerController.view, self.qualityControl, self.logView ]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 8;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:self.topLayoutGuide.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.playerController.view.heightAnchor constraintEqualToAnchor:self.view.heightAnchor multiplier:0.5],
    ]];
    [self.playerController didMoveToParentViewController:self];

    self.videoID = FirstVideoID;
    [self play];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    NSString *videoID = YTVideoIDFromText(textField.text);
    if (videoID) {
        [textField resignFirstResponder];
        self.videoID = videoID;
        [self play];
    } else {
        [self log:@"That is not a YouTube link or video ID"];
    }
    return NO;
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
                                         self.videoID, (long)maxHeight]];

    YTStreamLoader *loader = [[YTStreamLoader alloc] init];
    __weak typeof(self) weakSelf = self;
    __weak YTStreamLoader *weakLoader = loader;
    // A loader that was replaced, because the quality changed meanwhile, is ignored.
    loader.log = ^(NSString *line) {
        if (weakLoader == weakSelf.loader) [weakSelf log:line];
    };
    self.loader = loader;
    [loader loadVideo:self.videoID maxHeight:maxHeight completion:^(AVURLAsset *asset, NSError *error) {
        if (!weakLoader || weakLoader != weakSelf.loader) return;
        if (!asset) return [weakSelf log:[NSString stringWithFormat:@"FAILED: %@", Describe(error)]];
        [player replaceCurrentItemWithPlayerItem:[AVPlayerItem playerItemWithAsset:asset]];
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
