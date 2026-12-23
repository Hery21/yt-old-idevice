#import "YTPixelView.h"

/// Our button: a chunky key with a word, an icon or both. It goes down when pressed.
@interface YTKey : YTPixelView

/// `title` may be nil.
+ (instancetype)keyWithTitle:(NSString *)title target:(id)target action:(SEL)action;
+ (instancetype)keyWithIcon:(YTIcon)icon name:(NSString *)name target:(id)target action:(SEL)action;

@property (nonatomic, copy) NSString *title;
@property (nonatomic) YTIcon icon;
/// In the accent colour, for the one thing that matters most.
@property (nonatomic) BOOL prominent;
/// The current theme, unless set.
@property (nonatomic) YTTheme theme;

@end
