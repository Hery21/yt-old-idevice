#import "YTHomeViewController.h"

#import "YTDialog.h"
#import "YTForYou.h"
#import "YTInnerTube.h"
#import "YTKey.h"
#import "YTLabel.h"
#import "YTLibrary.h"
#import "YTSettings.h"
#import "YTSetupView.h"
#import "YTSignInViewController.h"
#import "YTVideo.h"
#import "YTVideoGrid.h"
#import "YTVideoID.h"
#import "YTWatchViewController.h"

typedef NS_ENUM(NSInteger, YTHomeMode) { YTHomeForYou, YTHomeKept, YTHomeSearch };

/// Recommendations older than this are made anew when the user comes back to them.
static const NSTimeInterval ForYouLifetime = 30 * 60;

@interface YTHomeViewController () <UITextFieldDelegate>
@property (nonatomic) YTHomeMode mode;
@property (nonatomic) YTPose pose;
@property (nonatomic, strong) NSDate *forYouDate;
/// Counts the times For you was asked for, so that a late answer to an earlier one is ignored.
@property (nonatomic) NSUInteger forYouNumber;
@property (nonatomic, strong) YTPixelView *header;
@property (nonatomic, strong) YTKey *backKey, *searchKey, *keptKey, *setupKey;
@property (nonatomic, strong) YTLabel *titleLabel;
@property (nonatomic, strong) YTPixelView *searchBox;
@property (nonatomic, strong) UITextField *searchField;
@property (nonatomic, strong) YTVideoGrid *grid;
@end

@implementation YTHomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    YTTheme theme = YTCurrentTheme();
    self.view.backgroundColor = YTUIColor(theme.background);
    __weak typeof(self) weakSelf = self;

    self.header = [[YTPixelView alloc] init];
    self.header.userInteractionEnabled = NO;
    self.header.draw = ^(YTCanvas canvas) { YTDrawHeader(canvas, theme, 100, weakSelf.pose); };
    self.backKey = [YTKey keyWithIcon:YTIconBack name:@"Back" target:self action:@selector(showForYou)];
    self.searchKey = [YTKey keyWithIcon:YTIconSearch name:@"Search" target:self action:@selector(startSearch)];
    self.keptKey = [YTKey keyWithIcon:YTIconKept name:@"Kept videos" target:self action:@selector(showKept)];
    self.setupKey = [YTKey keyWithIcon:YTIconSetup name:@"Setup" target:self action:@selector(showSetup)];
    self.titleLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];

    self.searchBox = [[YTPixelView alloc] init];
    self.searchBox.draw = ^(YTCanvas canvas) {
        YTFillStepped(canvas, 0, 0, canvas.width, canvas.height, theme.accent);
        YTFillStepped(canvas, 1, 1, canvas.width - 2, canvas.height - 2, theme.background);
    };
    self.searchField = [[UITextField alloc] init];
    self.searchField.font = YTTitleFont();
    self.searchField.textColor = self.searchField.tintColor = YTUIColor(theme.text);
    self.searchField.attributedPlaceholder = [[NSAttributedString alloc]
        initWithString:@"Search, or paste a link"
            attributes:@{ NSForegroundColorAttributeName : YTUIColor(theme.quietText), NSFontAttributeName : YTQuietFont() }];
    self.searchField.returnKeyType = UIReturnKeySearch;
    self.searchField.enablesReturnKeyAutomatically = YES;
    self.searchField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.searchField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.searchField.keyboardAppearance = theme.isDark ? UIKeyboardAppearanceDark : UIKeyboardAppearanceLight;
    self.searchField.delegate = self;
    [self.searchBox addSubview:self.searchField];

    self.grid = [[YTVideoGrid alloc] init];
    self.grid.select = ^(YTVideo *video) { [weakSelf watchVideo:video]; };
    self.grid.hold = ^(YTVideo *video) { YTShowVideoMenu(video, weakSelf.view); };
    self.grid.poseDidChange = ^(YTPose pose) {
        weakSelf.pose = pose;
        [weakSelf.header redraw];
    };

    for (UIView *view in @[ self.header, self.grid, self.backKey, self.titleLabel, self.searchBox, self.searchKey, self.keptKey, self.setupKey ]) {
        [self.view addSubview:view];
    }
    [self setMode:YTHomeForYou];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat width = YTArtPixels(self.view.bounds.size.width), height = YTArtPixels(self.view.bounds.size.height);
    // The top 10 are behind the status bar.
    CGFloat y = 13, left = self.mode == YTHomeForYou ? 16 : 50;
    self.header.frame = YTArtRect(0, 0, width, 40);
    self.backKey.frame = YTArtRect(16, y, 28, 20);
    self.titleLabel.frame = YTArtRect(left, y, 150, 18);
    self.setupKey.frame = YTArtRect(width - 16 - 32, y, 32, 20);
    self.keptKey.frame = YTArtRect(width - 54 - 32, y, 32, 20);
    self.searchKey.frame = YTArtRect(width - 92 - 32, y, 32, 20);
    self.searchBox.frame = YTArtRect(left, y, width - 130 - left, 20);
    self.searchField.frame = CGRectInset(self.searchBox.bounds, YTPoints(6), YTPoints(1));
    self.grid.frame = YTArtRect(0, 44, width, height - 44);
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return YTCurrentTheme().isDark ? UIStatusBarStyleLightContent : UIStatusBarStyleDefault;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.mode == YTHomeKept) [self showKept];
    BOOL old = !self.forYouDate || -self.forYouDate.timeIntervalSinceNow > ForYouLifetime;
    if (self.mode == YTHomeForYou && (old || self.grid.empty)) [self showForYou];
}

- (void)setMode:(YTHomeMode)mode {
    _mode = mode;
    self.backKey.hidden = mode == YTHomeForYou;
    self.searchBox.hidden = mode != YTHomeSearch;
    self.titleLabel.hidden = mode == YTHomeSearch;
    self.titleLabel.text = mode == YTHomeKept ? @"Kept" : @"For you";
    [self.searchField resignFirstResponder];
    [self.view setNeedsLayout];
}

#pragma mark - For you and kept

- (void)showForYou {
    self.mode = YTHomeForYou;
    self.forYouDate = [NSDate date];
    NSUInteger number = ++self.forYouNumber;
    [self.grid showLoading];
    __weak typeof(self) weakSelf = self;
    YTLoadForYou(^(NSArray<YTVideo *> *videos, NSError *error) {
        if (number != weakSelf.forYouNumber || weakSelf.mode != YTHomeForYou) return;
        [weakSelf.grid showVideos:videos
                             line:error ? @"That did not work." : @"Watch something. I'll take notes."
                           reason:error ? error.localizedDescription : @"Search for a video, or sign in to bring the channels you follow."
                           failed:error != nil];
    });
}

- (void)showKept {
    self.mode = YTHomeKept;
    [self.grid showVideos:[YTSharedLibrary() watchLater]
                     line:@"Nothing kept."
                   reason:@"Hold a finger on a video to keep it for later."
                   failed:NO];
}

#pragma mark - Search

- (void)startSearch {
    self.mode = YTHomeSearch;
    [self.searchField becomeFirstResponder];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    NSString *videoID = YTVideoIDFromText(textField.text);
    if (videoID) {
        YTVideo *video = [[YTVideo alloc] init];
        video.videoID = videoID;
        [self watchVideo:video];
    } else {
        [self.grid loadRequest:YTSearchRequest(textField.text)];
    }
    return NO;
}

#pragma mark - Other screens

- (void)watchVideo:(YTVideo *)video {
    [self.searchField resignFirstResponder];
    [self.navigationController pushViewController:[[YTWatchViewController alloc] initWithVideo:video] animated:NO];
}

- (void)showSetup {
    [self.searchField resignFirstResponder];
    __weak typeof(self) weakSelf = self;
    YTSetupView *setup = [[YTSetupView alloc] init];
    YTDialog *dialog = [YTDialog showInView:self.view title:@"Setup" content:setup];
    __weak YTDialog *weakDialog = dialog;
    setup.signIn = ^{
        [weakDialog close];
        [weakSelf.navigationController pushViewController:[[YTSignInViewController alloc] init] animated:NO];
    };
    setup.historyWasCleared = ^{ weakSelf.forYouDate = nil; };
}

@end
