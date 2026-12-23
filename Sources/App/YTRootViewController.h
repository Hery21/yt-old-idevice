#import <UIKit/UIKit.h>

@class YTVideo;

/// Holds the other screens, and above them the watch screen, which can shrink into a corner.
@interface YTRootViewController : UIViewController
- (void)watchVideo:(YTVideo *)video;
/// Stops the video, if there is one.
- (void)closeWatch;
@end
