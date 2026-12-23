#import <AVFoundation/AVFoundation.h>

@class YTPlayerInfo;

/// Gets a video's streams from YouTube, and makes assets of them that AVPlayer can play.
/// This is the only class that knows where streams come from.
/// Assets do not retain their loader: keep it for as long as they play.
@interface YTStreamLoader : NSObject <AVAssetResourceLoaderDelegate>

/// Called on the main queue with a line about each step, never with YouTube's stream URLs:
/// they contain the user's IP address.
@property (nonatomic, copy) void (^log)(NSString *line);

/// The qualities the iPad can play, best first, such as 1080. Empty until the video is loaded.
@property (nonatomic, copy, readonly) NSArray<NSNumber *> *qualities;

/// Calls `completion` once, on the main queue. After success, `qualities` has at least one entry.
- (void)loadVideo:(NSString *)videoID completion:(void (^)(YTPlayerInfo *info, NSError *error))completion;

/// `quality` is one of `qualities`, or 0 to let AVPlayer choose as it goes.
- (AVURLAsset *)assetWithQuality:(NSInteger)quality;

@end
