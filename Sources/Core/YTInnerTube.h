#import <Foundation/Foundation.h>

/// Requests for lists of videos, to YouTube's private "InnerTube" API, as its mobile website makes them.
/// YTVideoPageFromReply reads the replies.

extern NSString *const YTInnerTubeErrorDomain;

/// Replaces the built-in client, for when YouTube stops accepting it. `file` is JSON:
/// {"id": "2", "userAgent": "…", "client": {"clientName": "…", "clientVersion": "…"}}
/// Nil brings back the built-in one. Returns NO, and changes nothing, if the file is unusable.
BOOL YTUseClient(NSData *file);

/// Searches for videos only: no channels, playlists or films.
NSURLRequest *YTSearchRequest(NSString *query);

NSURLRequest *YTChannelVideosRequest(NSString *channelID);
NSURLRequest *YTChannelPlaylistsRequest(NSString *channelID);
NSURLRequest *YTPlaylistRequest(NSString *playlistID);
NSURLRequest *YTRelatedVideosRequest(NSString *videoID);

/// The page after one that `request`, any of the lists above, brought.
NSURLRequest *YTNextPageRequest(NSURLRequest *request, NSString *continuation);
