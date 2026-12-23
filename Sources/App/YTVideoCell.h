#import <UIKit/UIKit.h>

@class YTVideo;

/// A video in a grid: picture with its length, title and channel.
@interface YTVideoCell : UICollectionViewCell
+ (CGFloat)heightForWidth:(CGFloat)width;
- (void)showVideo:(YTVideo *)video;
@end
