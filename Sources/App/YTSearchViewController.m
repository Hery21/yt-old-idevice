#import "YTSearchViewController.h"

#import "YTInnerTube.h"
#import "YTNetwork.h"
#import "YTVideo.h"
#import "YTVideoCell.h"
#import "YTVideoID.h"
#import "YTVideoPage.h"
#import "YTWatchViewController.h"

static NSString *const CellID = @"video";
static const CGFloat Spacing = 16;

@interface YTSearchViewController () <UISearchBarDelegate, UICollectionViewDelegateFlowLayout>
@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) UILabel *messageLabel;
@property (nonatomic, copy) NSArray *videos;
@property (nonatomic, copy) NSString *continuation;
/// Counts the searches, so that a late reply to an earlier one can be told apart.
@property (nonatomic) NSUInteger searchNumber;
@end

@implementation YTSearchViewController

- (instancetype)init {
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.sectionInset = UIEdgeInsetsMake(Spacing, Spacing, Spacing, Spacing);
    layout.minimumInteritemSpacing = Spacing;
    layout.minimumLineSpacing = Spacing;
    return [super initWithCollectionViewLayout:layout];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.collectionView.backgroundColor = [UIColor whiteColor];
    self.collectionView.alwaysBounceVertical = YES;
    self.collectionView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.collectionView registerClass:[YTVideoCell class] forCellWithReuseIdentifier:CellID];

    self.messageLabel = [[UILabel alloc] init];
    self.messageLabel.textAlignment = NSTextAlignmentCenter;
    self.messageLabel.textColor = [UIColor grayColor];
    self.messageLabel.numberOfLines = 0;
    self.collectionView.backgroundView = self.messageLabel;

    self.searchBar = [[UISearchBar alloc] init];
    self.searchBar.placeholder = @"Search YouTube or paste a link";
    self.searchBar.delegate = self;
    self.navigationItem.titleView = self.searchBar;
    self.navigationItem.backBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Back"
                                                                             style:UIBarButtonItemStylePlain
                                                                            target:nil
                                                                            action:nil];
}

- (void)watch:(YTVideo *)video {
    [self.navigationController pushViewController:[[YTWatchViewController alloc] initWithVideo:video] animated:YES];
}

#pragma mark - Search

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
    NSString *videoID = YTVideoIDFromText(searchBar.text);
    if (videoID) {
        YTVideo *video = [[YTVideo alloc] init];
        video.videoID = videoID;
        [self watch:video];
        return;
    }
    self.searchNumber++;
    self.videos = nil;
    self.continuation = nil;
    [self.collectionView reloadData];
    [self load:YTSearchRequest(searchBar.text)];
}

/// Adds the videos that `request` brings to the end of the grid.
- (void)load:(NSURLRequest *)request {
    NSUInteger searchNumber = self.searchNumber;
    NSString *continuation = self.continuation;
    self.continuation = nil; // So that scrolling does not ask for the same page twice.
    self.messageLabel.text = self.videos.count ? nil : @"Loading…";
    __weak typeof(self) weakSelf = self;
    YTLoadVideoPage(request, ^(YTVideoPage *page, NSError *error) {
        if (searchNumber != weakSelf.searchNumber) return;
        if (error && weakSelf.videos.count) {
            weakSelf.continuation = continuation; // Scrolling on tries again.
        } else {
            [weakSelf showPage:page error:error];
        }
    });
}

- (void)showPage:(YTVideoPage *)page error:(NSError *)error {
    self.videos = [(self.videos ?: @[]) arrayByAddingObjectsFromArray:page.videos ?: @[]];
    self.continuation = page.continuation;
    [self.collectionView reloadData];
    if (self.videos.count) {
        self.messageLabel.text = nil;
    } else {
        self.messageLabel.text = error ? error.localizedDescription : @"No videos found";
    }
}

#pragma mark - Grid

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return (NSInteger)self.videos.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    YTVideoCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:CellID forIndexPath:indexPath];
    cell.video = self.videos[(NSUInteger)indexPath.item];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView
       willDisplayCell:(UICollectionViewCell *)cell
    forItemAtIndexPath:(NSIndexPath *)indexPath {
    BOOL nearTheEnd = (NSUInteger)indexPath.item + 8 >= self.videos.count;
    if (nearTheEnd && self.continuation) [self load:YTNextPageRequest(YTSearchRequest(@""), self.continuation)];
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    [self.searchBar resignFirstResponder];
    [self watch:self.videos[(NSUInteger)indexPath.item]];
}

- (CGSize)collectionView:(UICollectionView *)collectionView
                    layout:(UICollectionViewLayout *)layout
    sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    // Three columns in portrait, four in landscape.
    CGFloat columns = round(collectionView.bounds.size.width / 256);
    CGFloat width = floor((collectionView.bounds.size.width - Spacing * (columns + 1)) / columns);
    return CGSizeMake(width, [YTVideoCell heightForWidth:width]);
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    [self.collectionViewLayout invalidateLayout];
}

@end
