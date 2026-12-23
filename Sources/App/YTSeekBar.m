#import "YTSeekBar.h"

#import "YTSettings.h"

/// Room for half the handle on both sides.
static const int Margin = 7;
static const int TrackTop = 14;

@implementation YTSeekBar

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    _theme = YTCurrentTheme();
    self.isAccessibilityElement = YES;
    self.accessibilityLabel = @"Position";
    self.accessibilityTraits = UIAccessibilityTraitAdjustable;
    __weak typeof(self) weakSelf = self;
    self.draw = ^(YTCanvas canvas) { [weakSelf drawOn:canvas]; };
    return self;
}

- (void)drawOn:(YTCanvas)canvas {
    int width = canvas.width - 2 * Margin, played = (int)lround(width * self.progress);
    YTFill(canvas, Margin, TrackTop, width, 4, self.theme.track);
    YTFill(canvas, Margin, TrackTop, played, 4, self.theme.accent);
    YTDrawHandle(canvas, self.theme, Margin + played, TrackTop + 1, self.asleep);
}

- (void)show:(double)progress {
    progress = isfinite(progress) ? MIN(MAX(progress, 0), 1) : 0;
    double width = MAX(YTArtPixels(self.bounds.size.width) - 2 * Margin, 1);
    BOOL moved = lround(progress * width) != lround(_progress * width);
    _progress = progress;
    if (moved) [self redraw];
}

- (void)setProgress:(double)progress {
    if (!self.tracking) [self show:progress];
}

- (void)setAsleep:(BOOL)asleep {
    if (_asleep == asleep) return;
    _asleep = asleep;
    [self redraw];
}

- (void)setTheme:(YTTheme)theme {
    _theme = theme;
    [self redraw];
}

- (void)follow:(UITouch *)touch done:(BOOL)done {
    CGFloat width = self.bounds.size.width - 2 * YTPoints(Margin);
    if (touch) [self show:([touch locationInView:self].x - YTPoints(Margin)) / width];
    if (self.drag) self.drag(self.progress, done);
}

- (BOOL)beginTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    [self follow:touch done:NO];
    return YES;
}

- (BOOL)continueTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    [self follow:touch done:NO];
    return YES;
}

- (void)endTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    [self follow:touch done:YES];
}

- (void)cancelTrackingWithEvent:(UIEvent *)event {
    [self follow:nil done:YES];
}

@end
