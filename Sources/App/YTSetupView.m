#import "YTSetupView.h"

#import "YTKey.h"
#import "YTLabel.h"
#import "YTLibrary.h"
#import "YTSettings.h"

static const CGFloat Width = 300, Height = 338, Left = 14;

@interface YTSetupView ()
@property (nonatomic, strong) YTKey *clearKey;
@property (nonatomic) BOOL clearIsConfirmed;
@end

@implementation YTSetupView

- (instancetype)init {
    self = [super initWithFrame:YTArtRect(0, 0, Width, Height)];
    if (!self) return nil;
    [self addTitle:@"Theme" y:8];
    for (NSInteger themeID = 0; themeID < YTThemeCount; themeID++) [self addTheme:themeID];

    [self addLineAt:114];
    [self addSwitchForKey:YTSkipSponsorsKey title:@"Skip sponsors"
                  details:@"Asks sponsor.ajay.app which parts to skip, without telling it which video you watch."
                        y:124];
    [self addSwitchForKey:YTShowLogKey title:@"Show the log" details:@"Under the video. For when something does not work." y:172];

    [self addLineAt:214];
    [self addTitle:@"Account" y:222];
    NSUInteger count = [YTSharedLibrary() subscriptions].count;
    [self addText:[NSString stringWithFormat:@"You follow %lu channels.", (unsigned long)count] y:237 width:Width - 2 * Left height:14];
    YTKey *signInKey = [YTKey keyWithTitle:@"Sign in with Google" target:self action:@selector(didTapSignIn)];
    signInKey.prominent = YES;
    signInKey.frame = YTArtRect(Left, 256, Width - 2 * Left, 24);
    [self addSubview:signInKey];

    [self addLineAt:292];
    self.clearKey = [YTKey keyWithTitle:@"Clear history" target:self action:@selector(clearHistory)];
    self.clearKey.frame = YTArtRect(Left, 302, 150, 24);
    [self addSubview:self.clearKey];
    NSString *version = [NSBundle mainBundle].infoDictionary[@"CFBundleShortVersionString"];
    YTLabel *versionLabel = [self addText:[@"OldTube " stringByAppendingString:version] y:302 width:Width - 2 * Left height:22];
    versionLabel.textAlignment = NSTextAlignmentRight;
    return self;
}

- (void)addTitle:(NSString *)title y:(CGFloat)y {
    YTLabel *label = [YTLabel labelWithFont:YTTitleFont() color:YTCurrentTheme().text];
    label.text = title;
    label.frame = YTArtRect(Left, y, Width - 2 * Left, 16);
    [self addSubview:label];
}

- (YTLabel *)addText:(NSString *)text y:(CGFloat)y width:(CGFloat)width height:(CGFloat)height {
    YTLabel *label = [YTLabel labelWithFont:YTQuietFont() color:YTCurrentTheme().quietText];
    label.text = text;
    label.numberOfLines = 0;
    label.frame = YTArtRect(Left, y, width, height);
    [self addSubview:label];
    return label;
}

- (void)addLineAt:(CGFloat)y {
    UIView *line = [[UIView alloc] initWithFrame:YTArtRect(Left, y, Width - 2 * Left, 1)];
    line.backgroundColor = YTUIColor(YTCurrentTheme().track);
    [self addSubview:line];
}

/// A small picture of each theme in its own colours.
- (void)addTheme:(NSInteger)themeID {
    YTTheme current = YTCurrentTheme(), theme = YTThemeWithID(themeID);
    BOOL selected = themeID == YTCurrentThemeID();
    CGFloat x = Left + themeID * 93;
    YTPixelView *picture = [[YTPixelView alloc] initWithFrame:YTArtRect(x, 28, 86, 60)];
    picture.draw = ^(YTCanvas canvas) {
        YTFillStepped(canvas, 0, 0, canvas.width, canvas.height, selected ? current.accent : current.track);
        YTFill(canvas, 2, 2, canvas.width - 4, canvas.height - 4, theme.background);
        YTFill(canvas, 2, 2, canvas.width - 4, 22, theme.sky[1]);
        YTFill(canvas, 8, 32, 50, 4, theme.text);
        YTFill(canvas, 8, 40, 34, 3, theme.quietText);
        YTFill(canvas, 8, 48, 24, 6, theme.accent);
    };
    picture.tag = themeID;
    picture.isAccessibilityElement = YES;
    picture.accessibilityLabel = YTThemeName(themeID);
    [picture addTarget:self action:@selector(didChooseTheme:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:picture];

    YTLabel *label = [YTLabel labelWithFont:selected ? YTTitleFont() : YTQuietFont() color:selected ? current.text : current.quietText];
    label.text = YTThemeName(themeID);
    label.textAlignment = NSTextAlignmentCenter;
    label.frame = YTArtRect(x, 91, 86, 16);
    [self addSubview:label];
}

- (void)didChooseTheme:(YTPixelView *)picture {
    YTChooseTheme(picture.tag);
}

- (void)addSwitchForKey:(NSString *)key title:(NSString *)title details:(NSString *)details y:(CGFloat)y {
    [self addTitle:title y:y];
    [self addText:details y:y + 15 width:Width - 2 * Left - 50 height:26];
    YTPixelView *control = [[YTPixelView alloc] initWithFrame:YTArtRect(Width - Left - 34, y + 2, 34, 18)];
    YTTheme theme = YTCurrentTheme();
    control.draw = ^(YTCanvas canvas) { YTDrawSwitch(canvas, theme, YTSetting(key)); };
    control.accessibilityIdentifier = key;
    control.isAccessibilityElement = YES;
    control.accessibilityLabel = title;
    [control addTarget:self action:@selector(didTapSwitch:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:control];
}

- (void)didTapSwitch:(YTPixelView *)control {
    NSString *key = control.accessibilityIdentifier;
    [[NSUserDefaults standardUserDefaults] setBool:!YTSetting(key) forKey:key];
    [control redraw];
}

- (void)didTapSignIn {
    self.signIn();
}

- (void)clearHistory {
    if (!self.clearIsConfirmed) {
        self.clearIsConfirmed = YES;
        self.clearKey.title = @"Really? All of it?";
        return;
    }
    [YTSharedLibrary() clearHistory];
    self.clearKey.title = @"Gone.";
    self.clearKey.enabled = NO;
    self.historyWasCleared();
}

@end
