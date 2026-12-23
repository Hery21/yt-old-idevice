#import <Foundation/Foundation.h>

/// The address of a channel's public feed, with its latest 15 videos.
NSURL *YTFeedURL(NSString *channelID);

/// The videos in a channel's feed, with their `published` date. Nil if it is not a feed.
/// `now` is for their age in `details`.
NSArray *YTVideosFromFeed(NSData *feed, NSDate *now);

/// The videos of several feeds, latest first.
NSArray *YTMergedFeeds(NSArray *feeds);

/// Such as "3 days ago".
NSString *YTAgeText(NSDate *date, NSDate *now);
