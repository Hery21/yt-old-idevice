#import <UIKit/UIKit.h>

@class YTLibrary;

// The user's choices, and what depends on them in every screen.

extern NSString *const YTDarkThemeKey;
/// Off at first: it asks another service, sponsor.ajay.app, about each video.
extern NSString *const YTSkipSponsorsKey;

BOOL YTSetting(NSString *key);

/// Posted after the theme has changed. Screens read their colours only once, so they have to be made anew.
extern NSString *const YTThemeDidChangeNotification;

UIColor *YTBackgroundColor(void);
UIColor *YTTextColor(void);
UIColor *YTSecondaryTextColor(void);
/// Behind pictures that have not arrived.
UIColor *YTPlaceholderColor(void);

/// History, watch later and subscriptions. Only for the main thread.
YTLibrary *YTSharedLibrary(void);
