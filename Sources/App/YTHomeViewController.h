#import <UIKit/UIKit.h>

@class YTVideo;

/// The first screen: recommended videos under a low bar. The same place shows searches and kept videos.
@interface YTHomeViewController : UIViewController
@property (nonatomic, copy) void (^watch)(YTVideo *video);
/// Shows what has changed since the user looked last.
- (void)refresh;
@end
