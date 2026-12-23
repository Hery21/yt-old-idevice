#import "YTPictureView.h"

#import "YTLabel.h"
#import "YTPixelView.h"
#import "YTSettings.h"

@interface YTPictureView ()
/// Hides the player while there is nothing to see. The player itself must not be hidden, or iOS may halt it.
@property (nonatomic, strong) UIView *coverView;
@property (nonatomic, strong) YTPixelView *rabbitView;
@property (nonatomic, strong) YTLabel *lineLabel;
@property (nonatomic, strong) YTLabel *reasonLabel;
@property (nonatomic) YTPose pose;
@end

@implementation YTPictureView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    self.backgroundColor = [UIColor blackColor];
    // On black, whatever the theme.
    YTTheme theme = YTThemeWithID(YTThemeDenim);
    _coverView = [[UIView alloc] init];
    _coverView.backgroundColor = [UIColor blackColor];
    [self addSubview:_coverView];
    _rabbitView = [[YTPixelView alloc] init];
    _rabbitView.userInteractionEnabled = NO;
    __weak typeof(self) weakSelf = self;
    _rabbitView.draw = ^(YTCanvas canvas) { YTDrawRabbit(canvas, theme, 12, canvas.height, weakSelf.pose); };
    _lineLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];
    _reasonLabel = [YTLabel labelWithFont:YTQuietFont() color:theme.quietText];
    _reasonLabel.numberOfLines = 2;
    _lineLabel.textAlignment = _reasonLabel.textAlignment = NSTextAlignmentCenter;
    for (UIView *view in @[ _rabbitView, _lineLabel, _reasonLabel ]) [_coverView addSubview:view];
    return self;
}

- (void)setPlayerView:(UIView *)playerView {
    [_playerView removeFromSuperview];
    _playerView = playerView;
    if (playerView) [self insertSubview:playerView belowSubview:self.coverView];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.playerView.frame = self.coverView.frame = self.bounds;
    CGFloat width = YTArtPixels(self.bounds.size.width), height = YTArtPixels(self.bounds.size.height);
    CGFloat middle = floor(width / 2), top = floor((height - YTRabbitHeight - 44) / 2);
    self.rabbitView.frame = YTArtRect(middle - floor(YTRabbitWidth / 2), top, YTRabbitWidth, YTRabbitHeight);
    self.lineLabel.frame = YTArtRect(16, top + YTRabbitHeight + 6, width - 32, 16);
    self.reasonLabel.frame = YTArtRect(16, top + YTRabbitHeight + 22, width - 32, 24);
}

- (void)showPose:(YTPose)pose line:(NSString *)line reason:(NSString *)reason {
    if (line && ![line isEqualToString:self.lineLabel.text]) {
        self.pose = pose;
        [self.rabbitView redraw];
    }
    self.lineLabel.text = line;
    self.reasonLabel.text = reason;
}

- (void)showLoading:(BOOL)loading failure:(NSString *)failure {
    self.coverView.hidden = !loading && !failure;
    if (failure) {
        [self showPose:YTPoseFailed line:@"That did not work." reason:failure];
    } else {
        [self showPose:YTPoseLooking line:loading ? @"Looking for it." : nil reason:nil];
    }
}

@end
