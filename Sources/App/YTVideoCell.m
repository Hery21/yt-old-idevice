#import "YTVideoCell.h"

#import "YTThumbnailView.h"
#import "YTVideo.h"

static const CGFloat TextHeight = 84;

@interface YTVideoCell ()
@property (nonatomic, strong) YTThumbnailView *thumbnailView;
@property (nonatomic, strong) UILabel *lengthLabel;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *detailsLabel;
@end

@implementation YTVideoCell

+ (CGFloat)heightForWidth:(CGFloat)width {
    return ceil(width * 9 / 16) + TextHeight;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;

    _thumbnailView = [[YTThumbnailView alloc] init];
    _thumbnailView.backgroundColor = [UIColor colorWithWhite:0.9 alpha:1];

    _lengthLabel = [[UILabel alloc] init];
    _lengthLabel.font = [UIFont boldSystemFontOfSize:12];
    _lengthLabel.textColor = [UIColor whiteColor];
    _lengthLabel.textAlignment = NSTextAlignmentCenter;
    _lengthLabel.backgroundColor = [UIColor colorWithWhite:0 alpha:0.8];

    _titleLabel = [[UILabel alloc] init];
    _titleLabel.font = [UIFont systemFontOfSize:15];
    _titleLabel.numberOfLines = 2;

    _detailsLabel = [[UILabel alloc] init];
    _detailsLabel.font = [UIFont systemFontOfSize:12];
    _detailsLabel.textColor = [UIColor grayColor];
    _detailsLabel.numberOfLines = 2;

    for (UIView *view in @[ _thumbnailView, _lengthLabel, _titleLabel, _detailsLabel ]) [self.contentView addSubview:view];
    return self;
}

- (void)setVideo:(YTVideo *)video {
    _video = video;
    self.thumbnailView.imageURL = [video thumbnailURL];
    self.lengthLabel.text = video.length;
    self.lengthLabel.hidden = !video.length;
    self.titleLabel.text = video.title;
    self.detailsLabel.text = [@[ video.channel ?: @"", video.details ?: @"" ] componentsJoinedByString:@"\n"];
    [self setNeedsLayout];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = self.contentView.bounds.size.width;
    CGFloat pictureHeight = self.contentView.bounds.size.height - TextHeight;
    self.thumbnailView.frame = CGRectMake(0, 0, width, pictureHeight);

    CGSize length = [self.lengthLabel sizeThatFits:CGSizeZero];
    self.lengthLabel.frame = CGRectMake(width - length.width - 12, pictureHeight - length.height - 6, length.width + 8, length.height + 2);

    CGFloat titleHeight = MIN(ceil([self.titleLabel sizeThatFits:CGSizeMake(width, 0)].height), 40);
    self.titleLabel.frame = CGRectMake(0, pictureHeight + 6, width, titleHeight);
    self.detailsLabel.frame = CGRectMake(0, CGRectGetMaxY(self.titleLabel.frame) + 2, width, 32);
}

@end
