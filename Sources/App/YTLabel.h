#import <UIKit/UIKit.h>

#import "YTTheme.h"

/// Titles, and whatever can be pressed.
UIFont *YTTitleFont(void);
/// Everything that matters less.
UIFont *YTQuietFont(void);

/// The same two for lists, where more has to fit. Three quarters of the size, which is still sharp on the iPad's screen.
UIFont *YTSmallTitleFont(void);
UIFont *YTSmallQuietFont(void);

/// Text on the pixel grid, with hard edges.
@interface YTLabel : UILabel
+ (instancetype)labelWithFont:(UIFont *)font color:(YTColor)color;
@end
