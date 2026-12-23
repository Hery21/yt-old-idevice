#import <Foundation/Foundation.h>

// YouTube's own embedded player, driven through its public "IFrame API".

/// The address by which the app tells the player who it is. YouTube asks for the app's ID here.
NSURL *YTEmbedOrigin(NSString *bundleID);

/// A page that contains only the player. It has to be loaded with `origin` as its address.
/// `start` is in seconds. With `ownControls` the player hides its controls, because the app has its own.
/// `subtitles` shows them if the video has any.
/// Nil if `videoID` is not a video ID.
///
/// The page sends messages to the handler "player": dictionaries with "event", which is "ready", "error" (with "code")
/// or, twice a second, "state" (with "time", "duration", "state", "title", "channel", "quality").
/// It has the functions play(), pause(), seek(seconds) and speed(rate).
NSString *YTEmbedPage(NSString *videoID, double start, BOOL ownControls, BOOL subtitles, NSURL *origin);

/// The player's states, as its API numbers them.
typedef enum { YTEmbedUnstarted = -1, YTEmbedEnded = 0, YTEmbedPlaying = 1, YTEmbedPaused = 2, YTEmbedBuffering = 3, YTEmbedCued = 5 } YTEmbedState;

/// The quality is YouTube's choice. `quality` is its name for the present one, such as "hd720". Gives "Auto (720p)".
NSString *YTEmbedQualityText(NSString *quality);

/// What an error code of the player means.
NSString *YTEmbedProblem(NSInteger code);
