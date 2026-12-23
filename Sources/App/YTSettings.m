#import "YTSettings.h"

#import "YTLibrary.h"

NSString *const YTDarkThemeKey = @"DarkTheme";
NSString *const YTSkipSponsorsKey = @"SkipSponsors";
NSString *const YTThemeDidChangeNotification = @"YTThemeDidChangeNotification";

BOOL YTSetting(NSString *key) {
    return [[NSUserDefaults standardUserDefaults] boolForKey:key];
}

UIColor *YTBackgroundColor(void) {
    return YTSetting(YTDarkThemeKey) ? [UIColor colorWithWhite:0.07 alpha:1] : [UIColor whiteColor];
}

UIColor *YTTextColor(void) {
    return YTSetting(YTDarkThemeKey) ? [UIColor colorWithWhite:0.93 alpha:1] : [UIColor blackColor];
}

UIColor *YTSecondaryTextColor(void) {
    return YTSetting(YTDarkThemeKey) ? [UIColor colorWithWhite:0.6 alpha:1] : [UIColor colorWithWhite:0.45 alpha:1];
}

UIColor *YTPlaceholderColor(void) {
    return YTSetting(YTDarkThemeKey) ? [UIColor colorWithWhite:0.2 alpha:1] : [UIColor colorWithWhite:0.9 alpha:1];
}

YTLibrary *YTSharedLibrary(void) {
    static YTLibrary *library;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
        library = [[YTLibrary alloc] initWithPath:[documents stringByAppendingPathComponent:@"library.json"]];
    });
    return library;
}
