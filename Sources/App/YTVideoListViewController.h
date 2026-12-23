#import <UIKit/UIKit.h>

@class YTVideo;

/// A grid of videos or playlists. It loads more while scrolling. Tapping plays, holding shows a menu.
@interface YTVideoListViewController : UICollectionViewController

/// If YES, the videos after a tapped one play when it ends.
@property (nonatomic) BOOL playsInOrder;

/// What tapping a video does, in place of opening the watch screen.
@property (nonatomic, copy) void (^selectVideo)(YTVideo *video);

/// If set, the menu offers to remove a video from this list.
@property (nonatomic, copy) void (^removeVideo)(YTVideo *video);

/// Empties the grid and fills it from one of the list requests in YTInnerTube.h.
- (void)loadRequest:(NSURLRequest *)request;

/// Shows videos from elsewhere. The message is for when there are none.
- (void)showVideos:(NSArray<YTVideo *> *)videos message:(NSString *)message;

- (void)watchVideos:(NSArray<YTVideo *> *)videos from:(NSUInteger)index;

@end
