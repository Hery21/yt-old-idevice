#import "YTVideoListViewController.h"

#import "YTChannelViewController.h"
#import "YTInnerTube.h"
#import "YTLibrary.h"
#import "YTMenu.h"
#import "YTNetwork.h"
#import "YTSettings.h"
#import "YTVideo.h"
#import "YTVideoCell.h"
#import "YTVideoPage.h"
#import "YTWatchViewController.h"

static NSString *const CellID = @"video";
static const CGFloat Spacing = 16;

@interface YTVideoListViewController () <UICollectionViewDelegateFlowLayout>
@property (nonatomic, strong) UILabel *messageLabel;
/// YTVideo or YTPlaylist objects.
@property (nonatomic, copy) NSArray *items;
/// The request that brought the first page. A late reply to an earlier one is ignored.
@property (nonatomic, strong) NSURLRequest *request;
@property (nonatomic, copy) NSString *continuation;
@end

@implementation YTVideoListViewController

- (instancetype)init {
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.sectionInset = UIEdgeInsetsMake(Spacing, Spacing, Spacing, Spacing);
    layout.minimumInteritemSpacing = Spacing;
    layout.minimumLineSpacing = Spacing;
    self = [super initWithCollectionViewLayout:layout];
    if (self) {
        _messageLabel = [[UILabel alloc] init];
        _messageLabel.textAlignment = NSTextAlignmentCenter;
        _messageLabel.textColor = YTSecondaryTextColor();
        _messageLabel.numberOfLines = 0;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.collectionView.backgroundColor = YTBackgroundColor();
    self.collectionView.backgroundView = self.messageLabel;
    self.collectionView.alwaysBounceVertical = YES;
    self.collectionView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    if (YTSetting(YTDarkThemeKey)) self.collectionView.indicatorStyle = UIScrollViewIndicatorStyleWhite;
    [self.collectionView registerClass:[YTVideoCell class] forCellWithReuseIdentifier:CellID];
    [self.collectionView addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self
                                                                                            action:@selector(showMenu:)]];
    self.navigationItem.backBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Back"
                                                                             style:UIBarButtonItemStylePlain
                                                                            target:nil
                                                                            action:nil];
}

#pragma mark - Content

- (void)showItems:(NSArray *)items message:(NSString *)message {
    self.items = items;
    self.messageLabel.text = items.count ? nil : message;
    if (self.isViewLoaded) [self.collectionView reloadData];
}

- (void)showVideos:(NSArray<YTVideo *> *)videos message:(NSString *)message {
    self.request = nil;
    self.continuation = nil;
    [self showItems:videos message:message];
}

- (void)loadRequest:(NSURLRequest *)request {
    [self showVideos:nil message:@"Loading…"];
    self.request = request;
    [self loadPage:request];
}

- (void)loadPage:(NSURLRequest *)pageRequest {
    NSURLRequest *firstRequest = self.request;
    NSString *continuation = self.continuation;
    self.continuation = nil; // So that scrolling does not ask for the same page twice.
    __weak typeof(self) weakSelf = self;
    YTLoadVideoPage(pageRequest, ^(YTVideoPage *page, NSError *error) {
        typeof(self) strongSelf = weakSelf;
        if (!strongSelf || firstRequest != strongSelf.request) return;
        if (error && strongSelf.items.count) {
            strongSelf.continuation = continuation; // Scrolling on tries again.
            return;
        }
        strongSelf.continuation = page.continuation;
        NSArray *newItems = page.videos.count ? page.videos : page.playlists;
        [strongSelf showItems:[(strongSelf.items ?: @[]) arrayByAddingObjectsFromArray:newItems ?: @[]]
                      message:error ? error.localizedDescription : @"Nothing found"];
    });
}

- (void)collectionView:(UICollectionView *)collectionView
       willDisplayCell:(UICollectionViewCell *)cell
    forItemAtIndexPath:(NSIndexPath *)indexPath {
    BOOL nearTheEnd = (NSUInteger)indexPath.item + 8 >= self.items.count;
    if (nearTheEnd && self.continuation) [self loadPage:YTNextPageRequest(self.request, self.continuation)];
}

#pragma mark - Choosing

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSUInteger index = (NSUInteger)indexPath.item;
    id item = self.items[index];
    if ([item isKindOfClass:[YTPlaylist class]]) {
        YTVideoListViewController *list = [[YTVideoListViewController alloc] init];
        list.title = [item title];
        list.playsInOrder = YES;
        [list loadRequest:YTPlaylistRequest([item playlistID])];
        [self.navigationController pushViewController:list animated:YES];
    } else if (self.selectVideo) {
        self.selectVideo(item);
    } else if (self.playsInOrder) {
        [self watchVideos:self.items from:index];
    } else {
        [self watchVideos:@[ item ] from:0];
    }
}

- (void)watchVideos:(NSArray<YTVideo *> *)videos from:(NSUInteger)index {
    UIViewController *watch = [[YTWatchViewController alloc] initWithVideos:videos startingAt:index];
    [self.navigationController pushViewController:watch animated:YES];
}

- (void)showMenu:(UILongPressGestureRecognizer *)press {
    if (press.state != UIGestureRecognizerStateBegan) return;
    NSIndexPath *indexPath = [self.collectionView indexPathForItemAtPoint:[press locationInView:self.collectionView]];
    if (!indexPath || ![self.items[(NSUInteger)indexPath.item] isKindOfClass:[YTVideo class]]) return;
    YTVideo *video = self.items[(NSUInteger)indexPath.item];

    NSMutableArray<NSString *> *titles = [NSMutableArray array];
    NSMutableArray<void (^)(void)> *actions = [NSMutableArray array];
    BOOL saved = [YTSharedLibrary() isInWatchLater:video.videoID];
    if (self.removeVideo) {
        [titles addObject:@"Remove"];
        [actions addObject:[^{ self.removeVideo(video); } copy]];
    }
    if (!saved) {
        [titles addObject:@"Watch later"];
        [actions addObject:[^{ [YTSharedLibrary() setVideo:video inWatchLater:YES]; } copy]];
    }
    if (video.channelID) {
        [titles addObject:[@"Go to " stringByAppendingString:video.channel ?: @"channel"]];
        [actions addObject:[^{
            [self.navigationController pushViewController:[[YTChannelViewController alloc] initWithChannelID:video.channelID
                                                                                                        name:video.channel]
                                                 animated:YES];
        } copy]];
    }
    if (!titles.count) return;
    YTShowMenu(self, [self.collectionView cellForItemAtIndexPath:indexPath], titles, NSNotFound,
               ^(NSUInteger index) { actions[index](); });
}

#pragma mark - Grid

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return (NSInteger)self.items.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    YTVideoCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:CellID forIndexPath:indexPath];
    id item = self.items[(NSUInteger)indexPath.item];
    if ([item isKindOfClass:[YTPlaylist class]]) {
        [cell showPlaylist:item];
    } else {
        [cell showVideo:item];
    }
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView
                    layout:(UICollectionViewLayout *)layout
    sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    // Three columns in portrait, four in landscape.
    CGFloat columns = MAX(1, round(collectionView.bounds.size.width / 256));
    CGFloat width = floor((collectionView.bounds.size.width - Spacing * (columns + 1)) / columns);
    return CGSizeMake(width, [YTVideoCell heightForWidth:width]);
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    [self.collectionViewLayout invalidateLayout];
}

@end
