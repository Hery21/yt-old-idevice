#import <Foundation/Foundation.h>

/// Requests to YouTube's private "InnerTube" API, and readers for its replies.
/// They speak as the visionOS app, whose stream URLs need no signature or token.

extern NSString *const YTInnerTubeErrorDomain;

/// The user agent that YouTube expects with every request, streams included.
extern NSString *const YTUserAgent;

/// Asks for an anonymous visitor ID, which the player request needs.
NSURLRequest *YTVisitorRequest(void);
NSString *YTVisitorDataFromReply(NSData *reply, NSError **error);

/// Asks how to play a video.
NSURLRequest *YTPlayerRequest(NSString *videoID, NSString *visitorData);
/// The video's HLS master playlist. If YouTube refuses the video, `error` holds its reason.
NSURL *YTPlaylistURLFromPlayerReply(NSData *reply, NSError **error);
