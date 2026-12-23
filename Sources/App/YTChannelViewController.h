#import "YTVideoListViewController.h"

/// A channel's videos or playlists, and a button to subscribe.
@interface YTChannelViewController : YTVideoListViewController
- (instancetype)initWithChannelID:(NSString *)channelID name:(NSString *)name;
@end
