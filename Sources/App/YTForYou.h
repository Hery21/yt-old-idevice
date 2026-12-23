#import <UIKit/UIKit.h>

@class YTVideo;

/// Puts together recommendations on the iPad: videos related to the last ones watched, and new ones from followed
/// channels. Calls `completion` once, on the main queue. No videos and no error means that there is nothing to go by yet.
void YTLoadForYou(void (^completion)(NSArray<YTVideo *> *videos, NSError *error));

/// The choices for one video, wherever it is shown: keeping it, and following its channel.
void YTShowVideoMenu(YTVideo *video, UIView *view);
