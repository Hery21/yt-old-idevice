#import "YTLibrary.h"
#import "YTTest.h"

static NSString *Path(void) {
    return [NSTemporaryDirectory() stringByAppendingPathComponent:@"yt-library-test.json"];
}

static NSString *BadPath(void) {
    return [Path() stringByAppendingPathExtension:@"bad"];
}

static YTLibrary *Library(void) {
    return [[YTLibrary alloc] initWithPath:Path()];
}

static void Reset(void) {
    [[NSFileManager defaultManager] removeItemAtPath:Path() error:NULL];
    [[NSFileManager defaultManager] removeItemAtPath:BadPath() error:NULL];
}

static YTVideo *Video(NSString *videoID) {
    YTVideo *video = [[YTVideo alloc] init];
    video.videoID = videoID;
    video.title = [@"Title " stringByAppendingString:videoID];
    video.channel = @"Channel";
    video.channelID = @"UC1";
    video.length = @"1:40";
    return video;
}

static NSString *IDs(NSArray *videos) {
    return [[videos valueForKey:@"videoID"] componentsJoinedByString:@" "];
}

static void StartsEmpty(void) {
    YTAssertEqual([Library() history], @[]);
    YTAssertEqual([Library() watchLater], @[]);
    YTAssertEqual([Library() subscriptions], @[]);
    YTAssert([Library() positionInVideo:@"a"] == 0);
}

static void KeepsHistoryWithTheLatestFirst(void) {
    YTLibrary *library = Library();
    [library recordVideo:Video(@"a") position:50 duration:100];
    [library recordVideo:Video(@"b") position:20 duration:100];
    [library recordVideo:Video(@"a") position:60 duration:100];
    for (YTLibrary *each in @[ library, Library() ]) {
        YTAssertEqual(IDs([each history]), @"a b");
        YTAssert([each positionInVideo:@"a"] == 60);
        YTVideo *video = [[each history] firstObject];
        YTAssertEqual([video title], @"Title a");
        YTAssertEqual([video channelID], @"UC1");
        YTAssertEqual([video length], @"1:40");
        YTAssertEqual([video details], nil);
    }
}

static void StartsOverWhatWasBarelyBegunOrFinished(void) {
    YTLibrary *library = Library();
    [library recordVideo:Video(@"a") position:9 duration:1000];
    YTAssert([library positionInVideo:@"a"] == 0);
    [library recordVideo:Video(@"a") position:949 duration:1000];
    YTAssert([library positionInVideo:@"a"] == 949);
    [library recordVideo:Video(@"a") position:950 duration:1000];
    YTAssert([library positionInVideo:@"a"] == 0);
    // Live video has no duration, and cannot be resumed.
    [library recordVideo:Video(@"a") position:500 duration:0];
    YTAssert([library positionInVideo:@"a"] == 0);
    [library recordVideo:Video(@"a") position:NAN duration:INFINITY];
    YTAssert([library positionInVideo:@"a"] == 0);
    YTAssertEqual(IDs([Library() history]), @"a");
}

static void ForgetsHistory(void) {
    YTLibrary *library = Library();
    for (NSString *videoID in @[ @"a", @"b", @"c" ]) [library recordVideo:Video(videoID) position:50 duration:100];
    [library removeFromHistory:@"b"];
    YTAssertEqual(IDs([Library() history]), @"c a");
    [library clearHistory];
    YTAssertEqual([Library() history], @[]);
}

static void LimitsHistory(void) {
    YTLibrary *library = Library();
    for (int i = 0; i < 502; i++) {
        [library recordVideo:Video([NSString stringWithFormat:@"%d", i]) position:50 duration:100];
    }
    YTAssert([[library history] count] == 500);
    YTAssertEqual([[[library history] lastObject] videoID], @"2");
}

static void KeepsWatchLater(void) {
    YTLibrary *library = Library();
    [library setVideo:Video(@"a") inWatchLater:YES];
    [library setVideo:Video(@"b") inWatchLater:YES];
    [library setVideo:Video(@"a") inWatchLater:YES];
    YTAssertEqual(IDs([Library() watchLater]), @"a b");
    YTAssert([Library() isInWatchLater:@"b"]);
    [library setVideo:Video(@"b") inWatchLater:NO];
    YTAssert(![Library() isInWatchLater:@"b"]);
    YTAssertEqual([Library() history], @[]);
}

static void KeepsSubscriptionsByName(void) {
    YTLibrary *library = Library();
    [library setSubscribed:YES toChannel:@"UC1" name:@"Beta"];
    [library setSubscribed:YES toChannel:@"UC2" name:@"alpha"];
    [library setSubscribed:YES toChannel:@"UC1" name:@"Beta"];
    YTAssertEqual([[[Library() subscriptions] valueForKey:@"name"] componentsJoinedByString:@" "], @"alpha Beta");
    YTAssert([Library() isSubscribedTo:@"UC1"]);
    [library setSubscribed:NO toChannel:@"UC1" name:nil];
    YTAssert(![Library() isSubscribedTo:@"UC1"]);
    [library setSubscribed:YES toChannel:@"UC3" name:nil];
    YTAssert([Library() isSubscribedTo:@"UC3"]);
}

static void AddsManySubscriptionsAtOnce(void) {
    YTLibrary *library = Library();
    [library setSubscribed:YES toChannel:@"UC1" name:@"old name"];
    [library addSubscriptions:@[ @{ @"id" : @"UC1", @"name" : @"a" }, @{ @"id" : @"UC2", @"name" : @"b" } ]];
    YTAssertEqual([[[Library() subscriptions] valueForKey:@"name"] componentsJoinedByString:@" "], @"a b");
}

static void SetsADamagedFileAside(void) {
    [@"{\"history\":[" writeToFile:Path() atomically:YES encoding:NSUTF8StringEncoding error:NULL];
    YTLibrary *library = Library();
    YTAssertEqual([library history], @[]);
    YTAssertEqual([NSString stringWithContentsOfFile:BadPath() encoding:NSUTF8StringEncoding error:NULL], @"{\"history\":[");
    [library setVideo:Video(@"a") inWatchLater:YES];
    YTAssertEqual(IDs([Library() watchLater]), @"a");
}

static void SkipsEntriesItCannotRead(void) {
    [@"{\"history\":[5,{\"title\":\"no id\"},{\"videoID\":\"a\",\"title\":7,\"position\":\"x\"}],\"watchLater\":{},"
     @"\"subscriptions\":[{\"name\":\"no id\"},{\"id\":\"UC1\"}]}" writeToFile:Path() atomically:YES encoding:NSUTF8StringEncoding error:NULL];
    YTLibrary *library = Library();
    YTAssertEqual(IDs([library history]), @"a");
    YTAssertEqual([[[library history] firstObject] title], nil);
    YTAssert([library positionInVideo:@"a"] == 0);
    YTAssert([library isSubscribedTo:@"UC1"]);
    YTAssert([[library subscriptions] count] == 1);
}

void YTRunLibraryTests(void) {
    void (*tests[])(void) = { StartsEmpty, KeepsHistoryWithTheLatestFirst, StartsOverWhatWasBarelyBegunOrFinished,
                              ForgetsHistory, LimitsHistory, KeepsWatchLater, KeepsSubscriptionsByName,
                              AddsManySubscriptionsAtOnce,
                              SetsADamagedFileAside, SkipsEntriesItCannotRead };
    for (size_t i = 0; i < sizeof(tests) / sizeof(*tests); i++) {
        Reset();
        tests[i]();
    }
    Reset();
}
