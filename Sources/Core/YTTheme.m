#import "YTTheme.h"

static const YTTheme Themes[YTThemeCount] = {
    [YTThemeSky] = {
        .background = 0xFFFFFF, .bar = 0xE3F1FC, .key = 0xC5E1F7, .text = 0x12264D, .quietText = 0x4F6F9C,
        .accent = 0x2B66D9, .onAccent = 0xFFFFFF, .track = 0xC5E1F7, .line = 0x12264D,
        .sky = { 0x6FB4EA, 0x8CC6F1, 0xAEDAF7, 0xD3ECFB }, .farRoofs = 0x5B93CF, .cloud = 0xFFFFFF,
        .rabbit = 0xFFFFFF, .rabbitShade = 0xC5DDF2, .isDark = NO,
    },
    [YTThemeDenim] = {
        .background = 0x172A4A, .bar = 0x20385F, .key = 0x2F4F80, .text = 0xF2F8FF, .quietText = 0x9DBBE0,
        .accent = 0x8CC6F1, .onAccent = 0x12264D, .track = 0x3A5C90, .line = 0x0B1730,
        .sky = { 0x1B3157, 0x27477A, 0x38639F, 0x5B8CC4 }, .farRoofs = 0x2A4A7C, .cloud = 0x7FA9D6,
        .rabbit = 0xE8F3FD, .rabbitShade = 0xA9C8E6, .isDark = YES,
    },
    [YTThemePurple] = {
        .background = 0x1E1733, .bar = 0x2A2047, .key = 0x3B2D63, .text = 0xF1E9DA, .quietText = 0xA396C9,
        .accent = 0xB79DF2, .onAccent = 0x1E1733, .track = 0x4A3A78, .line = 0x0F0B1C,
        .sky = { 0x3A2A66, 0x56408C, 0x7C61B5, 0xA58AD6 }, .farRoofs = 0x4B3780, .cloud = 0x8E76C6,
        .rabbit = 0xE4DAF8, .rabbitShade = 0x9E88D2, .isDark = YES,
    },
};

static YTThemeID Valid(NSInteger themeID) {
    return themeID >= 0 && themeID < YTThemeCount ? (YTThemeID)themeID : YTThemeSky;
}

YTTheme YTThemeWithID(NSInteger themeID) {
    return Themes[Valid(themeID)];
}

NSString *YTThemeName(NSInteger themeID) {
    return [@[ @"Sky", @"Denim", @"Purple" ] objectAtIndex:Valid(themeID)];
}
