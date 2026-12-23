#import "YTFeed.h"
#import "YTTest.h"
#import "YTVideo.h"

static NSString *Entry(NSString *videoID, NSString *title, NSString *published) {
    return [NSString stringWithFormat:@"<entry><yt:videoId>%@</yt:videoId><yt:channelId>UC1</yt:channelId><title>%@</title>"
                                      @"<author><name>Blender</name><uri>u</uri></author><published>%@</published>"
                                      @"<media:group><media:title>other</media:title></media:group></entry>", videoID, title, published];
}

static NSArray *Videos(NSString *entries) {
    NSString *feed = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
        @"<feed xmlns:yt=\"http://www.youtube.com/xml/schemas/2015\" xmlns:media=\"http://search.yahoo.com/mrss/\" xmlns=\"http://www.w3.org/2005/Atom\">"
        @"<title>The channel</title><author><name>Not this</name></author><published>2005-01-01T00:00:00+00:00</published>%@</feed>", entries];
    return YTVideosFromFeed([feed dataUsingEncoding:NSUTF8StringEncoding], [NSDate dateWithTimeIntervalSince1970:1766448000]);
}

static void ReadsAFeed(void) {
    // 1766448000 is 2025-12-23 00:00 UTC.
    NSArray *videos = Videos([Entry(@"a", @"Tom &amp; Jerry", @"2025-12-20T02:00:00+02:00") stringByAppendingString:Entry(@"b", @"B", @"nonsense")]);
    NSArray *expected = @[ @"a", @"b" ];
    YTAssertEqual([videos valueForKey:@"videoID"], expected);
    YTVideo *video = [videos firstObject];
    YTAssertEqual([video title], @"Tom & Jerry");
    YTAssertEqual([video channel], @"Blender");
    YTAssertEqual([video channelID], @"UC1");
    YTAssertEqual([video published], [NSDate dateWithTimeIntervalSince1970:1766448000 - 3 * 86400]);
    YTAssertEqual([video details], @"3 days ago");
    YTAssertEqual([[videos lastObject] details], nil);
}

static void TellsAnEmptyFeedFromNone(void) {
    YTAssertEqual(Videos(@""), @[]);
    YTAssertEqual(YTVideosFromFeed([@"<html><body>Not found" dataUsingEncoding:NSUTF8StringEncoding], [NSDate date]), nil);
    YTAssertEqual(YTVideosFromFeed([NSData data], [NSDate date]), nil);
}

static void MergesFeedsByDate(void) {
    NSArray *first = Videos([Entry(@"new", @"", @"2025-12-20T00:00:00+00:00") stringByAppendingString:Entry(@"old", @"", @"2025-12-01T00:00:00+00:00")]);
    NSArray *second = Videos([Entry(@"middle", @"", @"2025-12-10T00:00:00+00:00") stringByAppendingString:Entry(@"undated", @"", @"")]);
    YTAssertEqual([[YTMergedFeeds(@[ second, first ]) valueForKey:@"videoID"] componentsJoinedByString:@" "], @"new middle old undated");
}

static void TellsAges(void) {
    NSDate *now = [NSDate dateWithTimeIntervalSince1970:1766448000];
    double seconds[] = { 0, 59 * 60, 60 * 60, 47 * 3600, 48 * 3600, 13 * 86400, 14 * 86400, 59 * 86400, 60 * 86400, 729 * 86400., 730 * 86400., -500 };
    NSArray *texts = @[ @"just now", @"59 minutes ago", @"60 minutes ago", @"47 hours ago", @"2 days ago", @"13 days ago", @"2 weeks ago",
                        @"8 weeks ago", @"2 months ago", @"24 months ago", @"2 years ago", @"just now" ];
    for (NSUInteger i = 0; i < [texts count]; i++) {
        YTAssertEqual(YTAgeText([now dateByAddingTimeInterval:-seconds[i]], now), [texts objectAtIndex:i]);
    }
}

void YTRunFeedTests(void) {
    YTAssertEqual([YTFeedURL(@"UC1") absoluteString], @"https://www.youtube.com/feeds/videos.xml?channel_id=UC1");
    ReadsAFeed();
    TellsAnEmptyFeedFromNone();
    MergesFeedsByDate();
    TellsAges();
}
