#import <AVFoundation/AVFoundation.h>

/// Turns a video ID into an asset that AVPlayer can play.
/// The asset does not retain its loader: keep the loader for as long as the asset plays.
@interface YTStreamLoader : NSObject <AVAssetResourceLoaderDelegate>

/// Must be set. Called on the main queue with a line about each step, never with
/// YouTube's stream URLs: they contain the user's IP address.
@property (nonatomic, copy) void (^log)(NSString *line);

/// Calls `completion` once, on the main queue, with either an asset or an error.
- (void)loadVideo:(NSString *)videoID
        maxHeight:(NSInteger)maxHeight
       completion:(void (^)(AVURLAsset *asset, NSError *error))completion;

@end
