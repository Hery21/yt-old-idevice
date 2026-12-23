#import "YTPlayerControls.h"

#import "YTDialog.h"
#import "YTKey.h"
#import "YTLabel.h"
#import "YTPlayback.h"
#import "YTPlayerInfo.h"
#import "YTSeekBar.h"
#import "YTSettings.h"
#import "YTTimeText.h"

@interface YTPlayerControls ()
@property (nonatomic, strong) YTSeekBar *seekBar;
@property (nonatomic, strong) YTKey *playKey, *backwardKey, *forwardKey, *subtitlesKey, *qualityKey, *speedKey, *fullScreenKey;
@property (nonatomic, strong) YTLabel *timeLabel;
@end

@implementation YTPlayerControls

+ (CGFloat)height {
    return 56;
}

- (instancetype)initWithTheme:(YTTheme)theme {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;
    self.backgroundColor = YTUIColor(theme.bar);

    _seekBar = [[YTSeekBar alloc] init];
    __weak typeof(self) weakSelf = self;
    _seekBar.drag = ^(double progress, BOOL done) { [weakSelf dragTo:progress done:done]; };
    _playKey = [YTKey keyWithIcon:YTIconPause name:@"Pause" target:self action:@selector(togglePlaying)];
    _playKey.prominent = YES;
    _backwardKey = [YTKey keyWithIcon:YTIconBackward name:@"Back 10 seconds" target:self action:@selector(goBackward)];
    _forwardKey = [YTKey keyWithIcon:YTIconForward name:@"On 10 seconds" target:self action:@selector(goForward)];
    _subtitlesKey = [YTKey keyWithTitle:@"CC" target:self action:@selector(chooseSubtitles)];
    _subtitlesKey.accessibilityLabel = @"Subtitles";
    _qualityKey = [YTKey keyWithTitle:@"Auto" target:self action:@selector(chooseQuality)];
    _speedKey = [YTKey keyWithTitle:@"1x" target:self action:@selector(chooseSpeed)];
    _fullScreenKey = [YTKey keyWithIcon:YTIconFullScreen name:@"Full screen" target:self action:@selector(didTapFullScreen)];
    _timeLabel = [YTLabel labelWithFont:YTQuietFont() color:theme.text];

    _seekBar.theme = theme;
    [self addSubview:_seekBar];
    [self addSubview:_timeLabel];
    for (YTKey *key in [self keys]) {
        key.theme = theme;
        [self addSubview:key];
    }
    return self;
}

- (NSArray<YTKey *> *)keys {
    return @[ self.playKey, self.backwardKey, self.forwardKey, self.subtitlesKey, self.qualityKey, self.speedKey, self.fullScreenKey ];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = YTArtPixels(self.bounds.size.width), top = 28, height = 22;
    // The seek bar has room for its handle inside, so that the track lines up with the keys.
    self.seekBar.frame = YTArtRect(9, 0, width - 18, 26);
    self.playKey.frame = YTArtRect(16, top, 38, height);
    self.backwardKey.frame = YTArtRect(60, top, 28, height);
    self.forwardKey.frame = YTArtRect(94, top, 28, height);
    self.fullScreenKey.frame = YTArtRect(width - 16 - 28, top, 28, height);
    self.speedKey.frame = YTArtRect(width - 50 - 38, top, 38, height);
    self.qualityKey.frame = YTArtRect(width - 94 - 40, top, 40, height);
    self.subtitlesKey.frame = YTArtRect(width - 140 - 26, top, 26, height);
    self.timeLabel.frame = YTArtRect(130, top, width - 170 - 130, height - 2);
}

- (void)refresh {
    YTPlayback *playback = self.playback;
    self.playKey.icon = playback.playing ? YTIconPause : YTIconPlay;
    self.playKey.accessibilityLabel = playback.playing ? @"Pause" : @"Play";
    self.subtitlesKey.hidden = playback.captionTracks.count == 0;
    self.subtitlesKey.prominent = playback.captionTrack != nil;
    self.qualityKey.title = playback.quality ? [NSString stringWithFormat:@"%ld", (long)playback.quality] : @"Auto";
    self.speedKey.title = [NSString stringWithFormat:@"%gx", playback.speed];
    self.seekBar.asleep = !playback.playing;
    if (self.seekBar.tracking) return;
    self.seekBar.progress = playback.position / playback.duration;
    [self showTime:playback.position];
}

- (void)showTime:(double)time {
    double duration = self.playback.duration;
    self.timeLabel.text = [NSString stringWithFormat:@"%@ / %@", YTTimeText(time), YTTimeText(duration)];
    BOOL fits = [self.timeLabel sizeThatFits:CGSizeZero].width <= self.timeLabel.bounds.size.width;
    if (!isfinite(duration) || !fits) self.timeLabel.text = YTTimeText(time);
}

#pragma mark - Keys

- (void)dragTo:(double)progress done:(BOOL)done {
    self.wasUsed();
    double duration = self.playback.duration;
    if (!isfinite(duration)) return;
    [self showTime:progress * duration];
    if (done) [self.playback seekTo:progress * duration];
}

- (void)togglePlaying {
    self.wasUsed();
    [self.playback togglePlaying];
}

- (void)goBackward {
    self.wasUsed();
    [self.playback seekTo:MAX(self.playback.position - 10, 0)];
}

- (void)goForward {
    self.wasUsed();
    double target = self.playback.position + 10;
    // Not past the end, which would close the video by accident.
    if (!(target >= self.playback.duration)) [self.playback seekTo:target];
}

- (void)didTapFullScreen {
    self.toggleFullScreen();
}

- (void)chooseQuality {
    self.wasUsed();
    YTPlayback *playback = self.playback;
    NSArray<NSNumber *> *qualities = [@[ @0 ] arrayByAddingObjectsFromArray:playback.qualities ?: @[]];
    NSMutableArray<NSString *> *options = [NSMutableArray array];
    for (NSNumber *quality in qualities) [options addObject:quality.integerValue ? quality.stringValue : @"Auto"];
    __weak typeof(self) weakSelf = self;
    [YTDialog showInView:self.menuView title:@"Quality" options:options selected:[qualities indexOfObject:@(playback.quality)]
                  choose:^(NSUInteger index) {
                      playback.quality = qualities[index].integerValue;
                      [weakSelf refresh];
                  }];
}

- (void)chooseSpeed {
    self.wasUsed();
    YTPlayback *playback = self.playback;
    NSArray<NSNumber *> *speeds = @[ @0.75, @1, @1.25, @1.5, @2 ];
    __weak typeof(self) weakSelf = self;
    [YTDialog showInView:self.menuView title:@"Speed" options:@[ @"0.75x", @"Normal", @"1.25x", @"1.5x", @"2x" ]
                selected:[speeds indexOfObject:@(playback.speed)]
                  choose:^(NSUInteger index) {
                      playback.speed = speeds[index].floatValue;
                      [weakSelf refresh];
                  }];
}

- (void)chooseSubtitles {
    self.wasUsed();
    YTPlayback *playback = self.playback;
    NSArray<YTCaptionTrack *> *tracks = playback.captionTracks;
    NSUInteger selected = playback.captionTrack ? [tracks indexOfObject:playback.captionTrack] + 1 : 0;
    __weak typeof(self) weakSelf = self;
    [YTDialog showInView:self.menuView title:@"Subtitles" options:[@[ @"Off" ] arrayByAddingObjectsFromArray:[tracks valueForKey:@"name"]]
                selected:selected
                  choose:^(NSUInteger index) {
                      playback.captionTrack = index ? tracks[index - 1] : nil;
                      [weakSelf refresh];
                  }];
}

@end
