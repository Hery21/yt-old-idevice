#import "YTForYou.h"

#import "YTDialog.h"
#import "YTFeed.h"
#import "YTInnerTube.h"
#import "YTLibrary.h"
#import "YTNetwork.h"
#import "YTRecommendations.h"
#import "YTSettings.h"
#import "YTVideo.h"
#import "YTVideoPage.h"

/// Enough for variety, few enough to load quickly.
static const NSUInteger MaxRelated = 4, MaxChannels = 12;

void YTLoadForYou(void (^completion)(NSArray<YTVideo *> *videos, NSError *error)) {
    NSArray *history = [YTSharedLibrary() history], *channels = [YTSharedLibrary() subscriptions];
    NSMutableArray *lists = [NSMutableArray array], *feeds = [NSMutableArray array];
    __block NSError *lastError = nil;
    dispatch_group_t group = dispatch_group_create();

    for (NSUInteger i = 0; i < MIN(history.count, MaxRelated); i++) {
        dispatch_group_enter(group);
        YTLoadVideoPage(YTRelatedVideosRequest([history[i] videoID]), ^(YTVideoPage *page, NSError *error) {
            if (page) [lists addObject:page.videos];
            if (error) lastError = error;
            dispatch_group_leave(group);
        });
    }
    // Other channels each time, if there are many.
    NSUInteger start = channels.count > MaxChannels ? arc4random_uniform((uint32_t)channels.count) : 0;
    for (NSUInteger i = 0; i < MIN(channels.count, MaxChannels); i++) {
        dispatch_group_enter(group);
        NSString *channelID = channels[(start + i) % channels.count][@"id"];
        YTSend([NSURLRequest requestWithURL:YTFeedURL(channelID)], ^(NSData *data, NSError *error) {
            if (error) lastError = error;
            dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
                NSArray *videos = data ? YTVideosFromFeed(data, [NSDate date]) : nil;
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (videos) [feeds addObject:videos];
                    dispatch_group_leave(group);
                });
            });
        });
    }
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        [lists insertObject:YTMergedFeeds(feeds) atIndex:0];
        NSArray *videos = YTRecommendedVideos(lists, [history valueForKey:@"videoID"]);
        completion(videos, videos.count ? nil : lastError);
    });
}

void YTShowVideoMenu(YTVideo *video, UIView *view) {
    YTLibrary *library = YTSharedLibrary();
    BOOL kept = [library isInWatchLater:video.videoID], followed = video.channelID && [library isSubscribedTo:video.channelID];
    NSMutableArray *options = [NSMutableArray arrayWithObject:kept ? @"Do not keep" : @"Keep"];
    if (video.channelID) [options addObject:followed ? @"Unfollow channel" : @"Follow channel"];
    [options addObject:@"Open in Safari"];
    [YTDialog showInView:view title:video.channel ?: @"Video" options:options selected:NSNotFound choose:^(NSUInteger index) {
        if (index == options.count - 1) {
            NSString *address = [@"https://www.youtube.com/watch?v=" stringByAppendingString:video.videoID];
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:address]];
        } else if (index == 0) {
            [library setVideo:video inWatchLater:!kept];
        } else {
            [library setSubscribed:!followed toChannel:video.channelID name:video.channel];
        }
    }];
}
