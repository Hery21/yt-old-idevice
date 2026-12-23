#import "YTSearchViewController.h"

#import "YTInnerTube.h"
#import "YTSettings.h"
#import "YTVideo.h"
#import "YTVideoID.h"

@interface YTSearchViewController () <UISearchBarDelegate>
@end

@implementation YTSearchViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    UISearchBar *searchBar = [[UISearchBar alloc] init];
    searchBar.placeholder = @"Search YouTube or paste a link";
    searchBar.delegate = self;
    if (YTSetting(YTDarkThemeKey)) searchBar.keyboardAppearance = UIKeyboardAppearanceDark;
    self.navigationItem.titleView = searchBar;
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
    NSString *videoID = YTVideoIDFromText(searchBar.text);
    if (videoID) {
        YTVideo *video = [[YTVideo alloc] init];
        video.videoID = videoID;
        [self watchVideos:@[ video ] from:0];
    } else {
        [self loadRequest:YTSearchRequest(searchBar.text)];
    }
}

@end
