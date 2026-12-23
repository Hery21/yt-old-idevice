#import "YTSignInViewController.h"

#import "YTGoogle.h"
#import "YTKey.h"
#import "YTLabel.h"
#import "YTLibrary.h"
#import "YTNetwork.h"
#import "YTSettings.h"

/// The user's own key, copied over USB. See the README.
static NSString *const ClientPath = @"/var/mobile/Media/OldTube/google.json";

@interface YTSignInViewController ()
@property (nonatomic, strong) YTGoogleClient *client;
@property (nonatomic, strong) YTDeviceCode *code;
@property (nonatomic, strong) NSDate *deadline;
@property (nonatomic, strong) NSMutableArray *channels;
@property (nonatomic) YTPose pose;
@property (nonatomic, strong) YTPixelView *rooftop;
@property (nonatomic, strong) YTKey *backKey;
@property (nonatomic, strong) YTLabel *titleLabel, *instructionLabel, *addressLabel, *statusLabel, *noteLabel;
@property (nonatomic, strong) UIView *codeView;
@end

@implementation YTSignInViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    YTTheme theme = YTCurrentTheme();
    self.view.backgroundColor = YTUIColor(theme.background);
    __weak typeof(self) weakSelf = self;
    self.rooftop = [[YTPixelView alloc] init];
    self.rooftop.draw = ^(YTCanvas canvas) { YTDrawRooftop(canvas, theme, weakSelf.pose); };
    self.backKey = [YTKey keyWithIcon:YTIconBack name:@"Back" target:self action:@selector(goBack)];
    self.titleLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];
    self.titleLabel.text = @"Sign in";
    self.instructionLabel = [YTLabel labelWithFont:YTQuietFont() color:theme.quietText];
    self.addressLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];
    self.codeView = [[UIView alloc] init];
    self.statusLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.accent];
    self.noteLabel = [YTLabel labelWithFont:YTQuietFont() color:theme.quietText];
    for (YTLabel *label in @[ self.instructionLabel, self.addressLabel, self.statusLabel, self.noteLabel ]) {
        label.textAlignment = NSTextAlignmentCenter;
        label.numberOfLines = 0;
    }
    for (UIView *view in @[ self.rooftop, self.backKey, self.titleLabel, self.instructionLabel, self.addressLabel, self.codeView,
                            self.statusLabel, self.noteLabel ]) {
        [self.view addSubview:view];
    }
    [self start];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat width = YTArtPixels(self.view.bounds.size.width);
    self.rooftop.frame = YTArtRect(0, 0, width, 82);
    self.backKey.frame = YTArtRect(16, 87, 28, 20);
    self.titleLabel.frame = YTArtRect(50, 87, width - 66, 18);
    self.instructionLabel.frame = YTArtRect(16, 132, width - 32, 14);
    self.addressLabel.frame = YTArtRect(16, 150, width - 32, 18);
    CGFloat codeWidth = YTArtPixels(self.codeView.bounds.size.width);
    self.codeView.frame = YTArtRect(floor((width - codeWidth) / 2), 182, codeWidth, 40);
    self.statusLabel.frame = YTArtRect(16, 238, width - 32, 32);
    self.noteLabel.frame = YTArtRect(40, 274, width - 80, 60);
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return YTCurrentTheme().isDark ? UIStatusBarStyleLightContent : UIStatusBarStyleDefault;
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:NO];
}

- (void)showStatus:(NSString *)status note:(NSString *)note pose:(YTPose)pose {
    self.statusLabel.text = status;
    self.noteLabel.text = note;
    self.pose = pose;
    [self.rooftop redraw];
}

- (void)fail:(NSError *)error {
    [self hideCode];
    [self showStatus:@"That did not work." note:error.localizedDescription pose:YTPoseFailed];
}

#pragma mark - Steps

- (void)start {
    NSData *file = [NSData dataWithContentsOfFile:ClientPath];
    self.client = file ? YTGoogleClientFromFile(file) : nil;
    if (!self.client) {
        return [self showStatus:file ? @"The key file is not right." : @"There is no key yet."
                           note:@"Signing in needs your own key from Google. The README says how to get one and where to put it."
                           pose:YTPoseFailed];
    }
    [self showStatus:@"Asking Google." note:nil pose:YTPoseLooking];
    __weak typeof(self) weakSelf = self;
    YTSendForAnyAnswer(YTDeviceCodeRequest(self.client), ^(NSData *data, NSError *error) {
        YTDeviceCode *code = data ? YTDeviceCodeFromReply(data, &error) : nil;
        if (!code) return [weakSelf fail:error];
        [weakSelf waitWithCode:code];
    });
}

- (void)waitWithCode:(YTDeviceCode *)code {
    self.code = code;
    self.deadline = [NSDate dateWithTimeIntervalSinceNow:code.lifetime];
    self.instructionLabel.text = @"On your phone or computer, open this and type the code:";
    self.addressLabel.text = code.address;
    [self showCode:code.userCode];
    [self showStatus:@"Waiting. No rush."
                note:@"Your password goes to Google, never to this app. The app may only read which channels you follow, once."
                pose:YTPoseIdle];
    [self askLater];
}

- (void)askLater {
    __weak typeof(self) weakSelf = self;
    // A little longer than asked for, so that Google does not have to slow us down.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((self.code.interval + 1) * NSEC_PER_SEC)), dispatch_get_main_queue(),
                   ^{ [weakSelf askForToken]; });
}

- (void)askForToken {
    if (self.deadline.timeIntervalSinceNow < 0) {
        [self hideCode];
        return [self showStatus:@"The code has expired." note:@"Go back and try again." pose:YTPoseFailed];
    }
    __weak typeof(self) weakSelf = self;
    YTSendForAnyAnswer(YTTokenRequest(self.client, self.code.deviceCode), ^(NSData *data, NSError *error) {
        // A lost connection is no reason to stop waiting.
        if (!data) return [weakSelf askLater];
        NSError *refusal = nil;
        NSString *token = YTAccessTokenFromReply(data, &refusal);
        if (refusal) return [weakSelf fail:refusal];
        if (!token) return [weakSelf askLater];
        [weakSelf hideCode];
        [weakSelf showStatus:@"Taking notes." note:nil pose:YTPoseLooking];
        weakSelf.channels = [NSMutableArray array];
        [weakSelf loadChannelsWithToken:token page:nil];
    });
}

- (void)loadChannelsWithToken:(NSString *)token page:(NSString *)pageToken {
    __weak typeof(self) weakSelf = self;
    YTSendForAnyAnswer(YTSubscriptionsRequest(token, pageToken), ^(NSData *data, NSError *error) {
        NSString *nextPage = nil;
        NSArray *channels = data ? YTSubscriptionsFromReply(data, &nextPage, &error) : nil;
        if (channels && nextPage && weakSelf) {
            [weakSelf.channels addObjectsFromArray:channels];
            return [weakSelf loadChannelsWithToken:token page:nextPage];
        }
        // Done, failed or left: in any case the app gives its access back.
        YTSendForAnyAnswer(YTRevokeRequest(token), ^(NSData *answer, NSError *revokeError) {});
        if (!channels) return [weakSelf fail:error];
        [weakSelf.channels addObjectsFromArray:channels];
        [weakSelf finish];
    });
}

- (void)finish {
    [YTSharedLibrary() addSubscriptions:self.channels];
    [self showStatus:[NSString stringWithFormat:@"%lu channels. Noted.", (unsigned long)self.channels.count]
                note:@"Their new videos now appear in For you. The app has signed out again, and kept no key to your account."
                pose:YTPoseIdle];
}

#pragma mark - Code

- (void)hideCode {
    self.instructionLabel.text = self.addressLabel.text = nil;
    [self showCode:@""];
}

/// Each letter on its own tile.
- (void)showCode:(NSString *)code {
    [self.codeView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.codeView.accessibilityLabel = code;
    self.codeView.isAccessibilityElement = code.length > 0;
    for (NSUInteger i = 0; i < code.length; i++) {
        NSString *letter = [code substringWithRange:NSMakeRange(i, 1)];
        if ([letter isEqualToString:@"-"]) continue; // A gap says the same.
        YTKey *tile = [YTKey keyWithTitle:letter target:nil action:NULL];
        tile.userInteractionEnabled = NO;
        tile.frame = YTArtRect(i * 32, 0, 28, 38);
        [self.codeView addSubview:tile];
    }
    self.codeView.bounds = YTArtRect(0, 0, code.length ? code.length * 32 - 4 : 0, 40);
    [self.view setNeedsLayout];
}

@end
