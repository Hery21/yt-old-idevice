#import <UIKit/UIKit.h>

@class YTVideo;

/// A video in a grid: picture with its length, title, channel and details.
@interface YTVideoCell : UICollectionViewCell
@property (nonatomic, strong) YTVideo *video;
+ (CGFloat)heightForWidth:(CGFloat)width;
@end
