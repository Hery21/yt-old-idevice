#import "YTSubscriptionsViewController.h"

#import "YTChannelViewController.h"
#import "YTFeed.h"
#import "YTLibrary.h"
#import "YTMenu.h"
#import "YTNetwork.h"
#import "YTSettings.h"

@interface YTSubscriptionsViewController ()
/// The channels whose videos are shown.
@property (nonatomic, copy) NSArray *loadedChannels;
@property (nonatomic) NSUInteger loadNumber;
@end

@implementation YTSubscriptionsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh
                                                                                           target:self
                                                                                           action:@selector(load)];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Channels"
                                                                             style:UIBarButtonItemStylePlain
                                                                            target:self
                                                                            action:@selector(showChannels:)];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (![self.loadedChannels isEqual:[YTSharedLibrary() subscriptions]]) [self load];
}

- (void)load {
    NSArray *channels = [YTSharedLibrary() subscriptions];
    self.loadedChannels = channels;
    NSUInteger loadNumber = ++self.loadNumber;
    if (!channels.count) {
        [self showVideos:nil message:@"Subscribe to channels, and their new videos appear here"];
        return;
    }
    [self showVideos:nil message:@"Loading…"];

    NSMutableArray *feeds = [NSMutableArray array];
    __block NSError *lastError = nil;
    dispatch_group_t group = dispatch_group_create();
    for (NSDictionary *channel in channels) {
        dispatch_group_enter(group);
        YTSend([NSURLRequest requestWithURL:YTFeedURL(channel[@"id"])], ^(NSData *data, NSError *error) {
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
        if (loadNumber != self.loadNumber) return;
        [self showVideos:YTMergedFeeds(feeds) message:lastError.localizedDescription ?: @"No videos yet"];
    });
}

- (void)showChannels:(UIBarButtonItem *)item {
    NSArray *channels = [YTSharedLibrary() subscriptions];
    if (!channels.count) return;
    YTShowMenu(self, item, [channels valueForKey:@"name"], NSNotFound, ^(NSUInteger index) {
        UIViewController *channel = [[YTChannelViewController alloc] initWithChannelID:channels[index][@"id"]
                                                                                  name:channels[index][@"name"]];
        [self.navigationController pushViewController:channel animated:YES];
    });
}

@end
