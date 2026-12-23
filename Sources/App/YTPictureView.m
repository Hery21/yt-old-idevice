#import "YTPictureView.h"

#import "YTLabel.h"
#import "YTPixelView.h"
#import "YTSettings.h"

@interface YTPictureView ()
@property (nonatomic, strong) YTLabel *subtitleLabel;
@property (nonatomic, strong) YTPixelView *rabbitView;
@property (nonatomic, strong) YTLabel *lineLabel;
@property (nonatomic, strong) YTLabel *reasonLabel;
@property (nonatomic) YTPose pose;
@end

@implementation YTPictureView

+ (Class)layerClass {
    return [AVPlayerLayer class];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    self.backgroundColor = [UIColor blackColor];
    // On black, whatever the theme.
    YTTheme theme = YTThemeWithID(YTThemeDenim);
    _subtitleLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];
    _subtitleLabel.backgroundColor = YTUIColor(theme.line);
    _subtitleLabel.textAlignment = NSTextAlignmentCenter;
    _subtitleLabel.numberOfLines = 0;
    _rabbitView = [[YTPixelView alloc] init];
    _rabbitView.userInteractionEnabled = NO;
    __weak typeof(self) weakSelf = self;
    _rabbitView.draw = ^(YTCanvas canvas) { YTDrawRabbit(canvas, theme, 12, canvas.height, weakSelf.pose); };
    _lineLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];
    _reasonLabel = [YTLabel labelWithFont:YTQuietFont() color:theme.quietText];
    _reasonLabel.numberOfLines = 2;
    _lineLabel.textAlignment = _reasonLabel.textAlignment = NSTextAlignmentCenter;
    for (UIView *view in @[ _rabbitView, _lineLabel, _reasonLabel, _subtitleLabel ]) [self addSubview:view];
    return self;
}

- (AVPlayer *)player {
    return [(AVPlayerLayer *)self.layer player];
}

- (void)setPlayer:(AVPlayer *)player {
    [(AVPlayerLayer *)self.layer setPlayer:player];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = YTArtPixels(self.bounds.size.width), height = YTArtPixels(self.bounds.size.height);
    CGFloat middle = floor(width / 2), top = floor((height - YTRabbitHeight - 44) / 2);
    self.rabbitView.frame = YTArtRect(middle - floor(YTRabbitWidth / 2), top, YTRabbitWidth, YTRabbitHeight);
    self.lineLabel.frame = YTArtRect(16, top + YTRabbitHeight + 6, width - 32, 16);
    self.reasonLabel.frame = YTArtRect(16, top + YTRabbitHeight + 22, width - 32, 24);

    CGSize size = [self.subtitleLabel sizeThatFits:CGSizeMake(self.bounds.size.width * 0.8, CGFLOAT_MAX)];
    CGFloat subtitleWidth = ceil(size.width / 2) + 8, subtitleHeight = ceil(size.height / 2) + 2;
    self.subtitleLabel.frame = YTArtRect(floor((width - subtitleWidth) / 2), height - self.coveredHeight - subtitleHeight - 8,
                                         subtitleWidth, subtitleHeight);
}

- (void)setSubtitle:(NSString *)subtitle {
    if (subtitle == _subtitle || [subtitle isEqualToString:_subtitle]) return;
    _subtitle = [subtitle copy];
    self.subtitleLabel.text = subtitle;
    self.subtitleLabel.hidden = !subtitle;
    [self setNeedsLayout];
}

- (void)setCoveredHeight:(CGFloat)coveredHeight {
    _coveredHeight = coveredHeight;
    [self setNeedsLayout];
}

- (void)showPose:(YTPose)pose line:(NSString *)line reason:(NSString *)reason {
    self.rabbitView.hidden = !line;
    if (line && ![line isEqualToString:self.lineLabel.text]) {
        self.pose = pose;
        [self.rabbitView redraw];
    }
    self.lineLabel.text = line;
    self.reasonLabel.text = reason;
}

- (void)showWaiting:(BOOL)waiting {
    [self showPose:YTPoseLooking line:waiting ? @"Looking for it." : nil reason:nil];
}

- (void)showFailure:(NSString *)reason {
    [self showPose:YTPoseFailed line:@"That did not work." reason:reason];
}

@end
