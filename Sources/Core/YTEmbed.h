#import <Foundation/Foundation.h>

// YouTube's own embedded player, driven through its public "IFrame API".

/// The address by which the app tells the player who it is. YouTube asks for the app's ID here.
NSURL *YTEmbedOrigin(NSString *bundleID);

/// A page that contains only the player. It has to be loaded with `origin` as its address.
/// `start` is in seconds. The player keeps its own controls, which show when it is tapped: only its menu can choose the
/// quality and the language of the subtitles.
/// Nil if `videoID` is not a video ID.
///
/// The page sends messages to the handler "player": dictionaries with "event", which is "ready", "error" (with "code")
/// or, twice a second, "state" (with "time", "duration", "state", "title", "channel", "quality").
/// It has the functions play(), pause(), seek(seconds) and speed(rate).
NSString *YTEmbedPage(NSString *videoID, double start, NSURL *origin);

/// The player's states, as its API numbers them.
typedef enum { YTEmbedUnstarted = -1, YTEmbedEnded = 0, YTEmbedPlaying = 1, YTEmbedPaused = 2, YTEmbedBuffering = 3, YTEmbedCued = 5 } YTEmbedState;

/// "720p" for the player's name "hd720". Nil if it is not known.
NSString *YTEmbedQualityText(NSString *quality);

/// What an error code of the player means.
NSString *YTEmbedProblem(NSInteger code);
