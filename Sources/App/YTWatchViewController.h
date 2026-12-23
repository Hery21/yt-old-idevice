#import <UIKit/UIKit.h>

@class YTVideo;

/// Plays a video. In portrait its details and the next videos are below. Landscape has only the picture and
/// a dark bar below it.
@interface YTWatchViewController : UIViewController
- (instancetype)initWithVideo:(YTVideo *)video;
@end
