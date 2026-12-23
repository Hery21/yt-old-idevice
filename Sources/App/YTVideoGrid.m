#import "YTVideoGrid.h"

#import "YTInnerTube.h"
#import "YTLabel.h"
#import "YTNetwork.h"
#import "YTPixelView.h"
#import "YTSettings.h"
#import "YTVideo.h"
#import "YTVideoCell.h"
#import "YTVideoPage.h"

static NSString *const CellID = @"video";
/// Around the videos and between them, in art pixels.
static const CGFloat Spacing = 16, Gap = 10;

@interface YTVideoGrid () <UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) YTLabel *lineLabel;
@property (nonatomic, strong) YTLabel *reasonLabel;
@property (nonatomic, copy) NSArray<YTVideo *> *videos;
/// The request that brought the first page. A late reply to an earlier one is ignored.
@property (nonatomic, strong) NSURLRequest *request;
@property (nonatomic, copy) NSString *continuation;
@end

@implementation YTVideoGrid

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    YTTheme theme = YTCurrentTheme();
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumInteritemSpacing = layout.minimumLineSpacing = YTPoints(Gap);
    _collectionView = [[UICollectionView alloc] initWithFrame:self.bounds collectionViewLayout:layout];
    _collectionView.backgroundColor = YTUIColor(theme.background);
    _collectionView.showsVerticalScrollIndicator = NO;
    _collectionView.alwaysBounceVertical = YES;
    _collectionView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    _collectionView.dataSource = self;
    _collectionView.delegate = self;
    [_collectionView registerClass:[YTVideoCell class] forCellWithReuseIdentifier:CellID];
    [_collectionView addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(didHold:)]];
    _lineLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];
    _reasonLabel = [YTLabel labelWithFont:YTQuietFont() color:theme.quietText];
    _reasonLabel.numberOfLines = 0;
    for (UIView *view in @[ _collectionView, _lineLabel, _reasonLabel ]) [self addSubview:view];
    _lineLabel.textAlignment = _reasonLabel.textAlignment = NSTextAlignmentCenter;
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (!CGSizeEqualToSize(self.collectionView.bounds.size, self.bounds.size)) {
        [self.collectionView.collectionViewLayout invalidateLayout];
        self.collectionView.frame = self.bounds;
    }
    CGFloat width = YTArtPixels(self.bounds.size.width), middle = floor(MIN(YTArtPixels(self.bounds.size.height) / 2, 120));
    self.lineLabel.frame = YTArtRect(Spacing, middle - 20, width - 2 * Spacing, 16);
    CGSize reasonSize = [self.reasonLabel sizeThatFits:CGSizeMake(YTPoints(width - 4 * Spacing), CGFLOAT_MAX)];
    self.reasonLabel.frame = YTArtRect(2 * Spacing, middle, width - 4 * Spacing, ceil(reasonSize.height / 2));
}

- (void)setInList:(BOOL)inList {
    if (inList == _inList) return;
    _inList = inList;
    [self.collectionView reloadData];
}

#pragma mark - Content

- (BOOL)isEmpty {
    return self.videos.count == 0;
}

- (void)setVideos:(NSArray<YTVideo *> *)videos line:(NSString *)line reason:(NSString *)reason pose:(YTPose)pose {
    self.videos = videos;
    self.lineLabel.text = self.empty ? line : nil;
    self.reasonLabel.text = self.empty ? reason : nil;
    [self setNeedsLayout];
    [self.collectionView reloadData];
    if (self.poseDidChange) self.poseDidChange(self.empty ? pose : YTPoseIdle);
}

- (void)showLoading {
    self.request = nil;
    self.continuation = nil;
    [self setVideos:nil line:@"Looking for it." reason:nil pose:YTPoseLooking];
    self.collectionView.contentOffset = CGPointZero;
}

- (void)showVideos:(NSArray<YTVideo *> *)videos line:(NSString *)line reason:(NSString *)reason failed:(BOOL)failed {
    [self showLoading];
    [self setVideos:videos line:line reason:reason pose:failed ? YTPoseFailed : YTPoseIdle];
}

- (void)loadRequest:(NSURLRequest *)request {
    [self showLoading];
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
        if (error && !strongSelf.empty) {
            strongSelf.continuation = continuation; // Scrolling on tries again.
            return;
        }
        strongSelf.continuation = page.continuation;
        [strongSelf setVideos:[(strongSelf.videos ?: @[]) arrayByAddingObjectsFromArray:page.videos ?: @[]]
                         line:error ? @"That did not work." : @"There is nothing."
                       reason:error ? error.localizedDescription : @"I checked."
                         pose:error ? YTPoseFailed : YTPoseIdle];
    });
}

#pragma mark - Collection view

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return (NSInteger)self.videos.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    YTVideoCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:CellID forIndexPath:indexPath];
    [cell showVideo:self.videos[(NSUInteger)indexPath.item] inList:self.inList];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView
       willDisplayCell:(UICollectionViewCell *)cell
    forItemAtIndexPath:(NSIndexPath *)indexPath {
    BOOL nearTheEnd = (NSUInteger)indexPath.item + 6 >= self.videos.count;
    if (nearTheEnd && self.continuation) [self loadPage:YTNextPageRequest(self.request, self.continuation)];
}

- (CGSize)collectionView:(UICollectionView *)collectionView
                    layout:(UICollectionViewLayout *)layout
    sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat total = YTArtPixels(collectionView.bounds.size.width);
    CGFloat columns = self.inList ? 1 : total > 400 ? 4 : 3;
    CGFloat width = YTPoints(floor((total - 2 * [self marginForWidth:total] - Gap * (columns - 1)) / columns));
    return CGSizeMake(width, [YTVideoCell heightForWidth:width inList:self.inList]);
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView
                        layout:(UICollectionViewLayout *)layout
        insetForSectionAtIndex:(NSInteger)section {
    CGFloat margin = YTPoints([self marginForWidth:YTArtPixels(collectionView.bounds.size.width)]);
    return UIEdgeInsetsMake(YTPoints(2), margin, YTPoints(Spacing), margin);
}

/// A narrow list, beside the player, has little room to give away.
- (CGFloat)marginForWidth:(CGFloat)width {
    return width < 250 ? 8 : Spacing;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    self.select(self.videos[(NSUInteger)indexPath.item]);
}

- (void)didHold:(UILongPressGestureRecognizer *)press {
    if (press.state != UIGestureRecognizerStateBegan) return;
    NSIndexPath *indexPath = [self.collectionView indexPathForItemAtPoint:[press locationInView:self.collectionView]];
    if (indexPath) self.hold(self.videos[(NSUInteger)indexPath.item]);
}

@end
