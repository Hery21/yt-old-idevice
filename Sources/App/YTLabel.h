#import <UIKit/UIKit.h>

#import "YTTheme.h"

/// Titles, and whatever can be pressed.
UIFont *YTTitleFont(void);
/// Everything that matters less.
UIFont *YTQuietFont(void);

/// Text on the pixel grid, with hard edges.
@interface YTLabel : UILabel
+ (instancetype)labelWithFont:(UIFont *)font color:(YTColor)color;
@end
