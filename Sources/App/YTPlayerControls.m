#import "YTPlayerControls.h"

#import "YTKey.h"
#import "YTLabel.h"
#import "YTPlayback.h"
#import "YTSeekBar.h"
#import "YTSettings.h"
#import "YTTimeText.h"

@interface YTPlayerControls ()
@property (nonatomic, strong) YTSeekBar *seekBar;
@property (nonatomic, strong) YTKey *playKey, *backwardKey, *forwardKey, *subtitlesKey, *speedKey, *expandKey;
@property (nonatomic, strong) YTLabel *timeLabel, *qualityLabel;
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
    _speedKey = [YTKey keyWithTitle:@"1x" target:self action:@selector(changeSpeed)];
    _speedKey.accessibilityLabel = @"Speed";
    _expandKey = [YTKey keyWithIcon:YTIconExpand name:@"Large picture" target:self action:@selector(didTapExpand)];
    _timeLabel = [YTLabel labelWithFont:YTSmallQuietFont() color:theme.text];
    _qualityLabel = [YTLabel labelWithFont:YTSmallQuietFont() color:theme.quietText];

    _seekBar.theme = theme;
    [self addSubview:_seekBar];
    [self addSubview:_timeLabel];
    [self addSubview:_qualityLabel];
    for (YTKey *key in [self keys]) {
        key.theme = theme;
        [self addSubview:key];
    }
    return self;
}

- (NSArray<YTKey *> *)keys {
    return @[ self.playKey, self.backwardKey, self.forwardKey, self.subtitlesKey, self.speedKey, self.expandKey ];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = YTArtPixels(self.bounds.size.width), top = 28, height = 22;
    CGFloat margin = width < 350 ? 8 : 16, right = width - margin;
    // The seek bar has room for its handle inside, so that the track lines up with the keys.
    self.seekBar.frame = YTArtRect(margin - 7, 0, width - 2 * (margin - 7), 26);
    self.playKey.frame = YTArtRect(margin, top, 38, height);
    self.backwardKey.frame = YTArtRect(margin + 44, top, 28, height);
    self.forwardKey.frame = YTArtRect(margin + 78, top, 28, height);
    self.expandKey.frame = YTArtRect(right - 28, top, 28, height);
    self.speedKey.frame = YTArtRect(right - 72, top, 38, height);
    self.subtitlesKey.frame = YTArtRect(right - 106, top, 28, height);
    CGFloat textLeft = margin + 114;
    self.timeLabel.frame = YTArtRect(textLeft, top, right - 112 - textLeft, 10);
    self.qualityLabel.frame = YTArtRect(textLeft, top + 11, right - 112 - textLeft, 10);
}

- (void)setExpanded:(BOOL)expanded {
    _expanded = expanded;
    self.expandKey.icon = expanded ? YTIconShrink : YTIconExpand;
    self.expandKey.accessibilityLabel = expanded ? @"Small picture" : @"Large picture";
}

- (void)refresh {
    YTPlayback *playback = self.playback;
    // YouTube's own controls replace all but the size of the picture.
    for (UIView *view in self.subviews) view.hidden = !playback.usesOurControls && view != self.expandKey;
    self.qualityLabel.text = playback.qualityText;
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

/// Goes to the next speed. A menu would cover the player, which YouTube does not allow.
- (void)changeSpeed {
    NSArray<NSNumber *> *speeds = @[ @1, @1.25, @1.5, @2, @0.75 ];
    NSUInteger next = ([speeds indexOfObject:@(self.playback.speed)] + 1) % speeds.count;
    self.playback.speed = speeds[next].floatValue;
    [self refresh];
}

- (void)didTapExpand {
    self.toggleExpanded();
}

- (void)toggleSubtitles {
    self.playback.subtitles = !self.playback.subtitles;
}

@end
