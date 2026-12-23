#import <UIKit/UIKit.h>

@class YTVideo;

/// A video: picture with its length, title and details. They stand below the picture in a grid, and beside it in a list.
@interface YTVideoCell : UICollectionViewCell
+ (CGFloat)heightForWidth:(CGFloat)width inList:(BOOL)inList;
- (void)showVideo:(YTVideo *)video inList:(BOOL)inList;
@end
