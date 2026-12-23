#import "YTVideoCell.h"

#import "YTLabel.h"
#import "YTPixelView.h"
#import "YTSettings.h"
#import "YTThumbnailView.h"
#import "YTVideo.h"

// In art pixels.
static const CGFloat TitleHeight = 32, DetailsLineHeight = 9;

/// A list row's picture. Narrow lists have small ones.
static CGFloat ListPictureWidth(CGFloat width) {
    return width > 250 ? 128 : 80;
}

@interface YTVideoCell ()
@property (nonatomic) BOOL inList;
@property (nonatomic, strong) YTThumbnailView *thumbnailView;
@property (nonatomic, strong) YTLabel *lengthLabel;
@property (nonatomic, strong) YTLabel *titleLabel;
@property (nonatomic, strong) YTLabel *detailsLabel;
@end

@implementation YTVideoCell

+ (CGFloat)heightForWidth:(CGFloat)width inList:(BOOL)inList {
    CGFloat pictureWidth = inList ? ListPictureWidth(YTArtPixels(width)) : YTArtPixels(width);
    return YTPoints(floor(pictureWidth * 9 / 16) + (inList ? 0 : 3 + TitleHeight + 2 * DetailsLineHeight));
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    YTTheme theme = YTCurrentTheme();
    _thumbnailView = [[YTThumbnailView alloc] init];
    _thumbnailView.backgroundColor = YTUIColor(theme.bar);
    // The same in every theme, because it lies on a photo.
    YTTheme dark = YTThemeWithID(YTThemeDenim);
    _lengthLabel = [YTLabel labelWithFont:YTSmallQuietFont() color:dark.text];
    _lengthLabel.backgroundColor = YTUIColor(dark.line);
    _lengthLabel.textAlignment = NSTextAlignmentCenter;
    _titleLabel = [YTLabel labelWithFont:YTSmallTitleFont() color:theme.text];
    _detailsLabel = [YTLabel labelWithFont:YTSmallQuietFont() color:theme.quietText];
    _titleLabel.numberOfLines = 3;
    for (UIView *view in @[ _thumbnailView, _lengthLabel, _titleLabel, _detailsLabel ]) [self.contentView addSubview:view];
    return self;
}

- (void)showVideo:(YTVideo *)video inList:(BOOL)inList {
    self.inList = inList;
    self.thumbnailView.imageURL = [video thumbnailURL];
    self.lengthLabel.text = video.length;
    self.lengthLabel.hidden = !video.length;
    self.titleLabel.text = video.title;
    self.detailsLabel.text = video.details ? [NSString stringWithFormat:@"%@ · %@", video.channel ?: @"", video.details] : video.channel;
    [self setNeedsLayout];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = YTArtPixels(self.contentView.bounds.size.width), height = YTArtPixels(self.contentView.bounds.size.height);
    CGFloat pictureWidth = self.inList ? ListPictureWidth(width) : width, pictureHeight = floor(pictureWidth * 9 / 16);
    self.thumbnailView.frame = YTArtRect(0, 0, pictureWidth, pictureHeight);
    CGFloat lengthWidth = ceil([self.lengthLabel sizeThatFits:CGSizeZero].width / 2) + 4;
    self.lengthLabel.frame = YTArtRect(pictureWidth - lengthWidth, pictureHeight - 10, lengthWidth, 10);

    CGFloat x = self.inList ? pictureWidth + 6 : 0, y = self.inList ? 0 : pictureHeight + 3, textWidth = width - x;
    CGFloat titleHeight = ceil([self.titleLabel sizeThatFits:CGSizeMake(YTPoints(textWidth), CGFLOAT_MAX)].height / 2);
    titleHeight = MIN(titleHeight, TitleHeight);
    self.titleLabel.frame = YTArtRect(x, y, textWidth, titleHeight);
    y += titleHeight + 1;
    // As many lines as there is room for, up to two.
    NSInteger lines = (NSInteger)MIN(MAX(floor((height - y) / DetailsLineHeight), 1), 2);
    self.detailsLabel.numberOfLines = lines;
    CGFloat detailsHeight = ceil([self.detailsLabel sizeThatFits:CGSizeMake(YTPoints(textWidth), CGFLOAT_MAX)].height / 2);
    self.detailsLabel.frame = YTArtRect(x, y, textWidth, MIN(detailsHeight, lines * DetailsLineHeight));
}

@end
