#import "YTRecommendations.h"

#import "YTVideo.h"

NSArray *YTRecommendedVideos(NSArray *lists, NSArray *watchedIDs) {
    NSMutableArray *videos = [NSMutableArray array];
    NSMutableSet *seenIDs = [NSMutableSet setWithArray:watchedIDs];
    BOOL more = YES;
    for (NSUInteger row = 0; more; row++) {
        more = NO;
        for (NSArray *list in lists) {
            if (row >= [list count]) continue;
            more = YES;
            YTVideo *video = [list objectAtIndex:row];
            if ([seenIDs containsObject:video.videoID]) continue;
            [seenIDs addObject:video.videoID];
            [videos addObject:video];
        }
    }
    return videos;
}
