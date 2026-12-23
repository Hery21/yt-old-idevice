#import <Foundation/Foundation.h>

#import "YTVideo.h"

/// What the user keeps: history with positions, watch later and subscriptions. All of it stays in one
/// JSON file on the iPad, which every change saves. Use it on one thread only.
@interface YTLibrary : NSObject {
  @private
    NSString *_path;
    NSMutableArray *_history;
    NSMutableArray *_watchLater;
    NSMutableArray *_subscriptions;
}

/// Reads the file, if there is one. A damaged file is kept beside it as "<name>.bad".
- (instancetype)initWithPath:(NSString *)path;

/// YTVideo objects, last watched first, at most 500.
- (NSArray *)history;
/// Puts the video first in the history, at `position` seconds of `duration`.
- (void)recordVideo:(YTVideo *)video position:(double)position duration:(double)duration;
/// Where to go on watching, in seconds. 0 for a video that was barely begun, or watched to the end.
- (double)positionInVideo:(NSString *)videoID;
- (void)removeFromHistory:(NSString *)videoID;
- (void)clearHistory;

/// YTVideo objects, last added first.
- (NSArray *)watchLater;
- (BOOL)isInWatchLater:(NSString *)videoID;
- (void)setVideo:(YTVideo *)video inWatchLater:(BOOL)inWatchLater;

/// Dictionaries with "id" and "name", by name.
- (NSArray *)subscriptions;
- (BOOL)isSubscribedTo:(NSString *)channelID;
- (void)setSubscribed:(BOOL)subscribed toChannel:(NSString *)channelID name:(NSString *)name;
/// Takes dictionaries like those of `subscriptions`. A channel that is already there gets the new name.
- (void)addSubscriptions:(NSArray *)channels;

@end
