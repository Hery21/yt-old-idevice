#import <UIKit/UIKit.h>

@class YTVideo;

/// Plays a video. In portrait its details and the next videos are below; full screen has only the picture,
/// with a bar that hides by itself. Landscape is always full screen.
@interface YTWatchViewController : UIViewController
- (instancetype)initWithVideo:(YTVideo *)video;
@end
