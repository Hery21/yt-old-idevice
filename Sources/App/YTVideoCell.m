#import "YTVideoCell.h"

#import "YTSettings.h"
#import "YTThumbnailView.h"
#import "YTVideo.h"
#import "YTVideoPage.h"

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
    _thumbnailView.backgroundColor = YTPlaceholderColor();

    _lengthLabel = [[UILabel alloc] init];
    _lengthLabel.font = [UIFont boldSystemFontOfSize:12];
    _lengthLabel.textColor = [UIColor whiteColor];
    _lengthLabel.textAlignment = NSTextAlignmentCenter;
    _lengthLabel.backgroundColor = [UIColor colorWithWhite:0 alpha:0.8];

    _titleLabel = [[UILabel alloc] init];
    _titleLabel.font = [UIFont systemFontOfSize:15];
    _titleLabel.textColor = YTTextColor();
    _titleLabel.numberOfLines = 2;

    _detailsLabel = [[UILabel alloc] init];
    _detailsLabel.font = [UIFont systemFontOfSize:12];
    _detailsLabel.textColor = YTSecondaryTextColor();
    _detailsLabel.numberOfLines = 2;

    for (UIView *view in @[ _thumbnailView, _lengthLabel, _titleLabel, _detailsLabel ]) [self.contentView addSubview:view];
    return self;
}

- (void)showVideo:(YTVideo *)video {
    [self showPicture:[video thumbnailURL]
                badge:video.length
                title:video.title
              details:[@[ video.channel ?: @"", video.details ?: @"" ] componentsJoinedByString:@"\n"]];
}

- (void)showPlaylist:(YTPlaylist *)playlist {
    [self showPicture:playlist.thumbnailURL badge:@"Playlist" title:playlist.title details:nil];
}

- (void)showPicture:(NSURL *)picture badge:(NSString *)badge title:(NSString *)title details:(NSString *)details {
    self.thumbnailView.imageURL = picture;
    self.lengthLabel.text = badge;
    self.lengthLabel.hidden = !badge;
    self.titleLabel.text = title;
    self.detailsLabel.text = details;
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
