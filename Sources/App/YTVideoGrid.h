#import <UIKit/UIKit.h>

#import "YTArt.h"

@class YTVideo;

/// Videos in three columns, or four in landscape, or in a list. It loads more while scrolling.
@interface YTVideoGrid : UIView

/// One below the other, with the text beside the picture.
@property (nonatomic) BOOL inList;
@property (nonatomic, copy) void (^select)(YTVideo *video);
/// The user held a finger on a video.
@property (nonatomic, copy) void (^hold)(YTVideo *video);
/// What the rabbit should do: look while loading, or show that something failed.
@property (nonatomic, copy) void (^poseDidChange)(YTPose pose);

/// Empties the grid and fills it from one of the list requests in YTInnerTube.h.
- (void)loadRequest:(NSURLRequest *)request;

/// Empties the grid until showVideos: brings something.
- (void)showLoading;

/// Shows videos from elsewhere. If there are none: a line, and below it the real reason or some advice.
- (void)showVideos:(NSArray<YTVideo *> *)videos line:(NSString *)line reason:(NSString *)reason failed:(BOOL)failed;

@property (nonatomic, readonly, getter=isEmpty) BOOL empty;

@end
