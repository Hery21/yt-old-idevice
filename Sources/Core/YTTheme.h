#import <Foundation/Foundation.h>

/// A colour as 0xRRGGBB.
typedef uint32_t YTColor;

typedef struct {
    YTColor background, bar, key, text, quietText, accent, onAccent;
    /// The unplayed part of the seek bar, thin lines and switches that are off.
    YTColor track;
    /// Outlines, and the edge below keys.
    YTColor line;
    /// The sky in four bands, from the top down.
    YTColor sky[4];
    YTColor farRoofs, cloud, rabbit, rabbitShade;
    BOOL isDark;
} YTTheme;

typedef enum { YTThemeSky, YTThemeDenim, YTThemePurple, YTThemeCount } YTThemeID;

/// Unknown numbers, such as from old settings, give the first theme.
YTTheme YTThemeWithID(NSInteger themeID);
NSString *YTThemeName(NSInteger themeID);
