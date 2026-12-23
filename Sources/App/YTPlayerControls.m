#import "YTPlayerControls.h"

#import "YTDialog.h"
#import "YTKey.h"
#import "YTLabel.h"
#import "YTPlayback.h"
#import "YTSeekBar.h"
#import "YTSettings.h"
#import "YTTimeText.h"

@interface YTPlayerControls ()
@property (nonatomic, strong) YTSeekBar *seekBar;
@property (nonatomic, strong) YTKey *playKey, *backwardKey, *forwardKey, *subtitlesKey, *speedKey;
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
    _subtitlesKey = [YTKey keyWithTitle:@"CC" target:self action:@selector(toggleSubtitles)];
    _subtitlesKey.accessibilityLabel = @"Subtitles";
    _speedKey = [YTKey keyWithTitle:@"1x" target:self action:@selector(chooseSpeed)];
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
    return @[ self.playKey, self.backwardKey, self.forwardKey, self.subtitlesKey, self.speedKey ];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = YTArtPixels(self.bounds.size.width), top = 28, height = 22;
    // The seek bar has room for its handle inside, so that the track lines up with the keys.
    self.seekBar.frame = YTArtRect(9, 0, width - 18, 26);
    self.playKey.frame = YTArtRect(16, top, 38, height);
    self.backwardKey.frame = YTArtRect(60, top, 28, height);
    self.forwardKey.frame = YTArtRect(94, top, 28, height);
    self.speedKey.frame = YTArtRect(width - 16 - 38, top, 38, height);
    self.subtitlesKey.frame = YTArtRect(width - 60 - 28, top, 28, height);
    self.timeLabel.frame = YTArtRect(130, top, width - 96 - 130, height - 2);
}

- (void)refresh {
    YTPlayback *playback = self.playback;
    self.playKey.icon = playback.playing ? YTIconPause : YTIconPlay;
    self.playKey.accessibilityLabel = playback.playing ? @"Pause" : @"Play";
    self.subtitlesKey.prominent = playback.subtitles;
    self.speedKey.title = [NSString stringWithFormat:@"%gx", playback.speed];
    self.seekBar.asleep = !playback.playing;
    if (self.seekBar.tracking) return;
    self.seekBar.progress = playback.duration > 0 ? playback.position / playback.duration : 0;
    [self showTime:playback.position];
}

- (void)showTime:(double)time {
    double duration = self.playback.duration;
    self.timeLabel.text = [NSString stringWithFormat:@"%@ / %@", YTTimeText(time), YTTimeText(duration)];
    BOOL fits = [self.timeLabel sizeThatFits:CGSizeZero].width <= self.timeLabel.bounds.size.width;
    if (duration <= 0 || !fits) self.timeLabel.text = YTTimeText(time);
}

#pragma mark - Keys

- (void)dragTo:(double)progress done:(BOOL)done {
    double duration = self.playback.duration;
    if (duration <= 0) return;
    [self showTime:progress * duration];
    if (done) [self.playback seekTo:progress * duration];
}

- (void)togglePlaying {
    [self.playback togglePlaying];
}

- (void)goBackward {
    [self.playback seekTo:MAX(self.playback.position - 10, 0)];
}

- (void)goForward {
    double target = self.playback.position + 10;
    // Not past the end, which would end the video by accident.
    if (target < self.playback.duration) [self.playback seekTo:target];
}

- (void)chooseSpeed {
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

- (void)toggleSubtitles {
    self.playback.subtitles = !self.playback.subtitles;
}

@end
