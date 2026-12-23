#import "YTLibrary.h"

#import "YTJSON.h"

static const NSUInteger HistoryLimit = 500;

// Entries are kept as they are in the file: dictionaries of strings and numbers.

static NSArray *VideoKeys(void) {
    return @[ @"videoID", @"title", @"channel", @"channelID", @"length", @"details" ];
}

static NSMutableDictionary *EntryFromVideo(YTVideo *video) {
    NSMutableDictionary *entry = [NSMutableDictionary dictionary];
    for (NSString *key in VideoKeys()) [entry setValue:[video valueForKey:key] forKey:key];
    return entry;
}

static NSArray *VideosFromEntries(NSArray *entries) {
    NSMutableArray *videos = [NSMutableArray array];
    for (id entry in entries) {
        YTVideo *video = [[YTVideo alloc] init];
        for (NSString *key in VideoKeys()) [video setValue:YTValueAt(entry, key, [NSString class]) forKey:key];
        [videos addObject:video];
    }
    return videos;
}

/// The entries of one list in the file that have an ID. The rest could not be used.
static NSMutableArray *Entries(NSDictionary *json, NSString *list, NSString *idKey) {
    NSMutableArray *entries = [NSMutableArray array];
    for (id entry in YTValueAt(json, list, [NSArray class])) {
        if (YTValueAt(entry, idKey, [NSString class])) [entries addObject:entry];
    }
    return entries;
}

static NSDictionary *FindEntry(NSArray *entries, NSString *idKey, NSString *entryID) {
    for (NSDictionary *entry in entries) {
        if ([[entry objectForKey:idKey] isEqualToString:entryID]) return entry;
    }
    return nil;
}

static void RemoveEntry(NSMutableArray *entries, NSString *idKey, NSString *entryID) {
    NSDictionary *entry = FindEntry(entries, idKey, entryID);
    if (entry) [entries removeObject:entry];
}

@interface YTLibrary ()
@property (nonatomic, copy) NSString *path;
@property (nonatomic, retain) NSMutableArray *historyEntries;
@property (nonatomic, retain) NSMutableArray *watchLaterEntries;
@property (nonatomic, retain) NSMutableArray *subscriptionEntries;
@end

@implementation YTLibrary

@synthesize path = _path;
@synthesize historyEntries = _history;
@synthesize watchLaterEntries = _watchLater;
@synthesize subscriptionEntries = _subscriptions;

- (instancetype)initWithPath:(NSString *)path {
    self = [super init];
    if (!self) return nil;
    self.path = path;

    NSData *data = [NSData dataWithContentsOfFile:path];
    NSDictionary *json = data ? YTJSONObject(data, NULL) : nil;
    if (data && !json) {
        NSString *badPath = [path stringByAppendingPathExtension:@"bad"];
        [[NSFileManager defaultManager] removeItemAtPath:badPath error:NULL];
        [[NSFileManager defaultManager] moveItemAtPath:path toPath:badPath error:NULL];
    }
    self.historyEntries = Entries(json, @"history", @"videoID");
    self.watchLaterEntries = Entries(json, @"watchLater", @"videoID");
    self.subscriptionEntries = Entries(json, @"subscriptions", @"id");
    return self;
}

- (void)save {
    NSDictionary *json = @{
        @"history" : self.historyEntries,
        @"watchLater" : self.watchLaterEntries,
        @"subscriptions" : self.subscriptionEntries,
    };
    [[NSJSONSerialization dataWithJSONObject:json options:0 error:NULL] writeToFile:self.path atomically:YES];
}

#pragma mark - History

- (NSArray *)history {
    return VideosFromEntries(self.historyEntries);
}

- (void)recordVideo:(YTVideo *)video position:(double)position duration:(double)duration {
    NSMutableDictionary *entry = EntryFromVideo(video);
    // Live video has no duration, and JSON has no NaN or infinity.
    if (isfinite(position) && isfinite(duration)) {
        [entry setValue:[NSNumber numberWithDouble:position] forKey:@"position"];
        [entry setValue:[NSNumber numberWithDouble:duration] forKey:@"duration"];
    }
    RemoveEntry(self.historyEntries, @"videoID", video.videoID);
    [self.historyEntries insertObject:entry atIndex:0];
    if ([self.historyEntries count] > HistoryLimit) [self.historyEntries removeLastObject];
    [self save];
}

- (double)positionInVideo:(NSString *)videoID {
    NSDictionary *entry = FindEntry(self.historyEntries, @"videoID", videoID);
    double position = [YTValueAt(entry, @"position", [NSNumber class]) doubleValue];
    double duration = [YTValueAt(entry, @"duration", [NSNumber class]) doubleValue];
    return position >= 10 && position < duration * 0.95 ? position : 0;
}

- (void)removeFromHistory:(NSString *)videoID {
    RemoveEntry(self.historyEntries, @"videoID", videoID);
    [self save];
}

- (void)clearHistory {
    [self.historyEntries removeAllObjects];
    [self save];
}

#pragma mark - Watch later

- (NSArray *)watchLater {
    return VideosFromEntries(self.watchLaterEntries);
}

- (BOOL)isInWatchLater:(NSString *)videoID {
    return FindEntry(self.watchLaterEntries, @"videoID", videoID) != nil;
}

- (void)setVideo:(YTVideo *)video inWatchLater:(BOOL)inWatchLater {
    RemoveEntry(self.watchLaterEntries, @"videoID", video.videoID);
    if (inWatchLater) [self.watchLaterEntries insertObject:EntryFromVideo(video) atIndex:0];
    [self save];
}

#pragma mark - Subscriptions

- (NSArray *)subscriptions {
    NSSortDescriptor *byName = [NSSortDescriptor sortDescriptorWithKey:@"name"
                                                             ascending:YES
                                                              selector:@selector(caseInsensitiveCompare:)];
    return [self.subscriptionEntries sortedArrayUsingDescriptors:@[ byName ]];
}

- (BOOL)isSubscribedTo:(NSString *)channelID {
    return FindEntry(self.subscriptionEntries, @"id", channelID) != nil;
}

- (void)setSubscribed:(BOOL)subscribed toChannel:(NSString *)channelID name:(NSString *)name {
    RemoveEntry(self.subscriptionEntries, @"id", channelID);
    if (subscribed) [self.subscriptionEntries addObject:@{ @"id" : channelID, @"name" : name ?: @"" }];
    [self save];
}

- (void)addSubscriptions:(NSArray *)channels {
    for (NSDictionary *channel in channels) {
        RemoveEntry(self.subscriptionEntries, @"id", [channel objectForKey:@"id"]);
        [self.subscriptionEntries addObject:channel];
    }
    [self save];
}

@end
