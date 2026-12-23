#import "YTSettings.h"

#import "YTLibrary.h"

NSString *const YTSkipSponsorsKey = @"SkipSponsors";
NSString *const YTShowLogKey = @"ShowLog";
NSString *const YTThemeDidChangeNotification = @"YTThemeDidChangeNotification";
static NSString *const ThemeKey = @"Theme";

BOOL YTSetting(NSString *key) {
    return [[NSUserDefaults standardUserDefaults] boolForKey:key];
}

NSInteger YTCurrentThemeID(void) {
    return [[NSUserDefaults standardUserDefaults] integerForKey:ThemeKey];
}

YTTheme YTCurrentTheme(void) {
    return YTThemeWithID(YTCurrentThemeID());
}

void YTChooseTheme(NSInteger themeID) {
    [[NSUserDefaults standardUserDefaults] setInteger:themeID forKey:ThemeKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:YTThemeDidChangeNotification object:nil];
}

UIColor *YTUIColor(YTColor color) {
    return [UIColor colorWithRed:(color >> 16 & 0xFF) / 255.0
                           green:(color >> 8 & 0xFF) / 255.0
                            blue:(color & 0xFF) / 255.0
                           alpha:1];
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
