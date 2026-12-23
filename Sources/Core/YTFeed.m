#import "YTFeed.h"

#import "YTVideo.h"

NSURL *YTFeedURL(NSString *channelID) {
    return [NSURL URLWithString:[@"https://www.youtube.com/feeds/videos.xml?channel_id=" stringByAppendingString:channelID]];
}

NSString *YTAgeText(NSDate *date, NSDate *now) {
    NSInteger minutes = (NSInteger)([now timeIntervalSinceDate:date] / 60);
    NSInteger hours = minutes / 60, days = hours / 24;
    // Each unit starts at two, so that none needs a singular.
    if (minutes < 2) return @"just now";
    if (hours < 2) return [NSString stringWithFormat:@"%ld minutes ago", (long)minutes];
    if (days < 2) return [NSString stringWithFormat:@"%ld hours ago", (long)hours];
    if (days < 14) return [NSString stringWithFormat:@"%ld days ago", (long)days];
    if (days < 60) return [NSString stringWithFormat:@"%ld weeks ago", (long)days / 7];
    if (days < 730) return [NSString stringWithFormat:@"%ld months ago", (long)days / 30];
    return [NSString stringWithFormat:@"%ld years ago", (long)days / 365];
}

@interface YTFeedReader : NSObject <NSXMLParserDelegate> {
  @private
    NSMutableArray *_videos;
    YTVideo *_video;
    NSMutableString *_text;
    NSDateFormatter *_dateFormatter;
}
/// Nil until a feed has begun.
@property (nonatomic, retain) NSMutableArray *videos;
/// The one being read.
@property (nonatomic, retain) YTVideo *video;
@property (nonatomic, retain) NSMutableString *text;
@property (nonatomic, retain) NSDateFormatter *dateFormatter;
@end

@implementation YTFeedReader

@synthesize videos = _videos;
@synthesize video = _video;
@synthesize text = _text;
@synthesize dateFormatter = _dateFormatter;

- (void)parser:(NSXMLParser *)parser
    didStartElement:(NSString *)name
       namespaceURI:(NSString *)namespaceURI
      qualifiedName:(NSString *)qualifiedName
         attributes:(NSDictionary *)attributes {
    if ([name isEqualToString:@"feed"]) self.videos = [NSMutableArray array];
    if ([name isEqualToString:@"entry"]) self.video = [[YTVideo alloc] init];
    self.text = [NSMutableString string];
}

- (void)parser:(NSXMLParser *)parser foundCharacters:(NSString *)string {
    [self.text appendString:string];
}

- (void)parser:(NSXMLParser *)parser
     didEndElement:(NSString *)name
      namespaceURI:(NSString *)namespaceURI
     qualifiedName:(NSString *)qualifiedName {
    // Before the first entry there is no video, so the feed's own title and date go nowhere.
    if ([name isEqualToString:@"yt:videoId"]) self.video.videoID = self.text;
    if ([name isEqualToString:@"yt:channelId"]) self.video.channelID = self.text;
    if ([name isEqualToString:@"title"]) self.video.title = self.text;
    if ([name isEqualToString:@"name"]) self.video.channel = self.text;
    if ([name isEqualToString:@"published"]) self.video.published = [self.dateFormatter dateFromString:self.text];
    if ([name isEqualToString:@"entry"]) {
        if (self.video.videoID) [self.videos addObject:self.video];
        self.video = nil;
    }
}

@end

NSArray *YTVideosFromFeed(NSData *feed, NSDate *now) {
    YTFeedReader *reader = [[YTFeedReader alloc] init];
    reader.dateFormatter = [[NSDateFormatter alloc] init];
    [reader.dateFormatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"en_US_POSIX"]];
    [reader.dateFormatter setDateFormat:@"yyyy-MM-dd'T'HH:mm:ssZZZZZ"];
    NSXMLParser *parser = [[NSXMLParser alloc] initWithData:feed];
    [parser setDelegate:reader];
    [parser parse];
    for (YTVideo *video in reader.videos) {
        if (video.published) video.details = YTAgeText(video.published, now);
    }
    return reader.videos;
}

/// Videos without a date go last.
static NSComparisonResult LatestFirst(id first, id second, void *context) {
    NSDate *never = [NSDate distantPast];
    return [([second published] ?: never) compare:([first published] ?: never)];
}

NSArray *YTMergedFeeds(NSArray *feeds) {
    NSMutableArray *videos = [NSMutableArray array];
    for (NSArray *feed in feeds) [videos addObjectsFromArray:feed];
    return [videos sortedArrayUsingFunction:LatestFirst context:NULL];
}
