#import "YTChannelViewController.h"

#import "YTInnerTube.h"
#import "YTLibrary.h"
#import "YTSettings.h"

@interface YTChannelViewController ()
@property (nonatomic, copy) NSString *channelID;
@property (nonatomic, strong) UISegmentedControl *kindControl;
@property (nonatomic, strong) UIBarButtonItem *subscribeItem;
@end

@implementation YTChannelViewController

- (instancetype)initWithChannelID:(NSString *)channelID name:(NSString *)name {
    self = [super init];
    if (self) {
        _channelID = [channelID copy];
        self.title = name;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.kindControl = [[UISegmentedControl alloc] initWithItems:@[ @"Videos", @"Playlists" ]];
    self.kindControl.selectedSegmentIndex = 0;
    [self.kindControl addTarget:self action:@selector(load) forControlEvents:UIControlEventValueChanged];
    self.subscribeItem = [[UIBarButtonItem alloc] initWithTitle:nil
                                                          style:UIBarButtonItemStylePlain
                                                         target:self
                                                         action:@selector(toggleSubscription)];
    self.navigationItem.rightBarButtonItems = @[ self.subscribeItem, [[UIBarButtonItem alloc] initWithCustomView:self.kindControl] ];
    [self showSubscription];
    [self load];
}

- (void)load {
    BOOL videos = self.kindControl.selectedSegmentIndex == 0;
    [self loadRequest:videos ? YTChannelVideosRequest(self.channelID) : YTChannelPlaylistsRequest(self.channelID)];
}

- (void)toggleSubscription {
    BOOL subscribed = [YTSharedLibrary() isSubscribedTo:self.channelID];
    [YTSharedLibrary() setSubscribed:!subscribed toChannel:self.channelID name:self.title];
    [self showSubscription];
}

- (void)showSubscription {
    self.subscribeItem.title = [YTSharedLibrary() isSubscribedTo:self.channelID] ? @"Unsubscribe" : @"Subscribe";
}

@end
