#import <UIKit/UIKit.h>

@class YTVideo;

typedef NS_ENUM(NSInteger, YTWatchLayout) {
    /// The picture with the video's details and the next videos.
    YTWatchDetails,
    /// Only the picture, as large as possible, and the bar below it.
    YTWatchExpanded,
    /// A small player, to look for something else meanwhile.
    YTWatchMini,
};

/// Plays a video. The screen that contains it gives it the whole screen, or miniSize when its layout is YTWatchMini.
/// It stays the same view all the time, because taking the player off the screen would stop it.
@interface YTWatchViewController : UIViewController

+ (CGSize)miniSize;

@property (nonatomic) YTWatchLayout layout;
@property (nonatomic, copy) void (^layoutDidChange)(void);
/// The user is done with it.
@property (nonatomic, copy) void (^close)(void);

- (void)playVideo:(YTVideo *)video;
- (void)stop;

@end
