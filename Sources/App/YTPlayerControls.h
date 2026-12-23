#import <UIKit/UIKit.h>

#import "YTTheme.h"

@class YTPlayback;

/// The player's bar: seek bar and keys. It works on `playback` directly.
@interface YTPlayerControls : UIView

- (instancetype)initWithTheme:(YTTheme)theme;

/// Its height in art pixels.
+ (CGFloat)height;

@property (nonatomic, strong) YTPlayback *playback;
/// Where menus appear.
@property (nonatomic, weak) UIView *menuView;
@property (nonatomic, copy) void (^toggleFullScreen)(void);
/// Any use of the bar, so that it can stay on screen.
@property (nonatomic, copy) void (^wasUsed)(void);

/// Shows the playback's present state.
- (void)refresh;

@end
