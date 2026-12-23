#import <Foundation/Foundation.h>

/// Requests to YouTube's private "InnerTube" API, and readers for its replies.
/// Players are asked for as the visionOS app, whose stream URLs need no signature or token.
/// Lists are asked for as the mobile website.

extern NSString *const YTInnerTubeErrorDomain;

/// The user agent that YouTube expects with the player request and with its streams.
NSString *YTPlayerUserAgent(void);

/// Replaces the built-in clients, for when YouTube stops accepting them. `file` is JSON:
/// {"player": {"id": "101", "userAgent": "…", "client": {"clientName": "…", "clientVersion": "…"}}, "lists": {…}}
/// Either one may be left out. Nil brings back both. Returns NO, and changes nothing, if the file is unusable.
BOOL YTUseClients(NSData *file);

/// Asks for an anonymous visitor ID, which the player request needs.
NSURLRequest *YTVisitorRequest(void);
NSString *YTVisitorDataFromReply(NSData *reply, NSError **error);

/// Asks how to play a video. YTPlayerInfoFromReply reads the reply.
NSURLRequest *YTPlayerRequest(NSString *videoID, NSString *visitorData);

/// Searches for videos only: no channels, playlists or films. YTVideoPageFromReply reads the reply.
NSURLRequest *YTSearchRequest(NSString *query);

// Other lists that YTVideoPageFromReply reads.
NSURLRequest *YTChannelVideosRequest(NSString *channelID);
NSURLRequest *YTChannelPlaylistsRequest(NSString *channelID);
NSURLRequest *YTPlaylistRequest(NSString *playlistID);
NSURLRequest *YTRelatedVideosRequest(NSString *videoID);

/// The page after one that `request`, any of the lists above, brought.
NSURLRequest *YTNextPageRequest(NSURLRequest *request, NSString *continuation);
