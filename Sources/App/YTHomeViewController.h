#import <UIKit/UIKit.h>

@class YTVideo;

/// The first screen: recommended videos under a rooftop. The same place shows searches and kept videos.
@interface YTHomeViewController : UIViewController
- (void)watchVideo:(YTVideo *)video;
@end
