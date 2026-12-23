#import <Foundation/Foundation.h>

/// Asks sponsor.ajay.app for parts of videos to skip: sponsors, self-promotion and reminders to subscribe.
/// `hashPrefix` is the first 4 hex digits of the video ID's SHA-256. Many videos share it, so the
/// service does not learn which one is being watched.
NSURL *YTSkipSegmentsURL(NSString *hashPrefix);

/// The parts of one video, as arrays of a start and an end in seconds. Empty if there are none.
NSArray *YTSkipSegmentsFromReply(NSData *reply, NSString *videoID);

/// Where to go on if `time` is inside a part to skip, or else a negative number.
double YTSkipTarget(NSArray *segments, double time);
