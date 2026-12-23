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
/// The picture is large, so the last key makes it small again.
@property (nonatomic) BOOL expanded;
@property (nonatomic, copy) void (^toggleExpanded)(void);

/// Shows the playback's present state.
- (void)refresh;

@end
