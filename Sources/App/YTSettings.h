#import <UIKit/UIKit.h>

#import "YTTheme.h"

@class YTLibrary;

// The user's choices, and what depends on them in every screen.

/// Off at first: it asks another service, sponsor.ajay.app, about each video.
extern NSString *const YTSkipSponsorsKey;
/// Shows what the player is doing in place of the next videos.
extern NSString *const YTShowLogKey;

BOOL YTSetting(NSString *key);

NSInteger YTCurrentThemeID(void);
YTTheme YTCurrentTheme(void);
/// Posts YTThemeDidChangeNotification. Screens read their colours only once, so they have to be made anew.
void YTChooseTheme(NSInteger themeID);
extern NSString *const YTThemeDidChangeNotification;

UIColor *YTUIColor(YTColor color);

/// History, kept videos and followed channels. Only for the main thread.
YTLibrary *YTSharedLibrary(void);
