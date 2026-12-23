#import <UIKit/UIKit.h>

@class YTVideo;

/// Plays a video. The title and the quality switch are below it in portrait;
/// in landscape the picture takes all the space. "Log" shows what the player is doing.
@interface YTWatchViewController : UIViewController
- (instancetype)initWithVideo:(YTVideo *)video;
@end
