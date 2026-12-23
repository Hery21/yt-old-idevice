#import "YTVideoCell.h"

#import "YTLabel.h"
#import "YTPixelView.h"
#import "YTSettings.h"
#import "YTThumbnailView.h"
#import "YTVideo.h"

/// Below the picture, in art pixels.
static const CGFloat TextHeight = 32;

@interface YTVideoCell ()
@property (nonatomic, strong) YTThumbnailView *thumbnailView;
@property (nonatomic, strong) YTLabel *lengthLabel;
@property (nonatomic, strong) YTLabel *titleLabel;
@property (nonatomic, strong) YTLabel *detailsLabel;
@end

@implementation YTVideoCell

+ (CGFloat)heightForWidth:(CGFloat)width {
    return YTPoints(floor(YTArtPixels(width) * 9 / 16) + TextHeight);
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    YTTheme theme = YTCurrentTheme();
    _thumbnailView = [[YTThumbnailView alloc] init];
    _thumbnailView.backgroundColor = YTUIColor(theme.bar);
    // The same in every theme, because it lies on a photo.
    YTTheme dark = YTThemeWithID(YTThemeDenim);
    _lengthLabel = [YTLabel labelWithFont:YTQuietFont() color:dark.text];
    _lengthLabel.backgroundColor = YTUIColor(dark.line);
    _lengthLabel.textAlignment = NSTextAlignmentCenter;
    _titleLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];
    _detailsLabel = [YTLabel labelWithFont:YTQuietFont() color:theme.quietText];
    for (UIView *view in @[ _thumbnailView, _lengthLabel, _titleLabel, _detailsLabel ]) [self.contentView addSubview:view];
    return self;
}

- (void)showVideo:(YTVideo *)video {
    self.thumbnailView.imageURL = [video thumbnailURL];
    self.lengthLabel.text = video.length;
    self.lengthLabel.hidden = !video.length;
    self.titleLabel.text = video.title;
    self.detailsLabel.text = video.details ? [NSString stringWithFormat:@"%@ · %@", video.channel ?: @"", video.details] : video.channel;
    [self setNeedsLayout];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = YTArtPixels(self.contentView.bounds.size.width);
    CGFloat pictureHeight = YTArtPixels(self.contentView.bounds.size.height) - TextHeight;
    self.thumbnailView.frame = YTArtRect(0, 0, width, pictureHeight);
    CGFloat lengthWidth = ceil([self.lengthLabel sizeThatFits:CGSizeZero].width / 2) + 6;
    self.lengthLabel.frame = YTArtRect(width - lengthWidth, pictureHeight - 13, lengthWidth, 13);
    self.titleLabel.frame = YTArtRect(0, pictureHeight + 3, width, 16);
    self.detailsLabel.frame = YTArtRect(0, pictureHeight + 19, width, 13);
}

@end
