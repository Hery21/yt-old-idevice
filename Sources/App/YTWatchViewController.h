#import <UIKit/UIKit.h>

@class YTVideo;

/// Plays videos one after another. In portrait the details and related videos are below the picture;
/// in landscape the picture takes all the space.
@interface YTWatchViewController : UIViewController
- (instancetype)initWithVideos:(NSArray<YTVideo *> *)videos startingAt:(NSUInteger)index;
@end
