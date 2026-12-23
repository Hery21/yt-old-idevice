#import <Foundation/Foundation.h>

/// One list out of several, such as the videos related to each one watched lately: the first of each, then the
/// second of each, and so on. Leaves out repeats, and videos whose IDs are in `watchedIDs`.
NSArray *YTRecommendedVideos(NSArray *lists, NSArray *watchedIDs);
