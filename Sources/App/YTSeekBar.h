#import "YTPixelView.h"

/// The player's seek bar. Its handle is the rabbit, who sleeps while the video is paused.
@interface YTSeekBar : YTPixelView
@property (nonatomic) YTTheme theme;
/// From 0 to 1. While the user drags, it follows the finger, and new values are ignored.
@property (nonatomic) double progress;
@property (nonatomic) BOOL asleep;
/// Called while dragging, and with `done` at the end.
@property (nonatomic, copy) void (^drag)(double progress, BOOL done);
@end
