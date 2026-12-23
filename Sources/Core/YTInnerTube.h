#import <Foundation/Foundation.h>

/// Requests to YouTube's private "InnerTube" API, and readers for its replies.
/// Players are asked for as the visionOS app, whose stream URLs need no signature or token.
/// Lists are asked for as the mobile website.

extern NSString *const YTInnerTubeErrorDomain;

/// The user agent that YouTube expects with the player request and with its streams.
extern NSString *const YTUserAgent;

/// Asks for an anonymous visitor ID, which the player request needs.
NSURLRequest *YTVisitorRequest(void);
NSString *YTVisitorDataFromReply(NSData *reply, NSError **error);

/// Asks how to play a video.
NSURLRequest *YTPlayerRequest(NSString *videoID, NSString *visitorData);
/// The video's HLS master playlist. If YouTube refuses the video, `error` holds its reason.
NSURL *YTPlaylistURLFromPlayerReply(NSData *reply, NSError **error);

/// Searches for videos only: no channels, playlists or films. YTVideoPageFromReply reads the reply.
NSURLRequest *YTSearchRequest(NSString *query);
NSURLRequest *YTNextSearchPageRequest(NSString *continuation);
