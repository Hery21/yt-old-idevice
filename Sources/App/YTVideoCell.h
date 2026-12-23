#import <UIKit/UIKit.h>

@class YTPlaylist, YTVideo;

/// A video or a playlist in a grid: picture, length, title, channel and details.
@interface YTVideoCell : UICollectionViewCell
+ (CGFloat)heightForWidth:(CGFloat)width;
- (void)showVideo:(YTVideo *)video;
- (void)showPlaylist:(YTPlaylist *)playlist;
@end
