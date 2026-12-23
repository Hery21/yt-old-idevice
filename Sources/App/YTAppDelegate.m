#import "YTAppDelegate.h"

#import <AVFoundation/AVFoundation.h>

#import "YTInnerTube.h"
#import "YTLibraryViewController.h"
#import "YTSearchViewController.h"
#import "YTSettings.h"
#import "YTSettingsViewController.h"
#import "YTSubscriptionsViewController.h"
#import "YTVideo.h"
#import "YTVideoID.h"

/// Can be replaced over USB if YouTube stops accepting the built-in clients. See the README.
static NSString *const ClientsPath = @"/var/mobile/Media/OldTube/clients.json";

@implementation YTAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Goes on in the background, and plays sound even when the iPad is set to silent.
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:NULL];

    NSData *clients = [NSData dataWithContentsOfFile:ClientsPath];
    if (clients) NSLog(@"OT clients.json is %@", YTUseClients(clients) ? @"in use" : @"unusable, so it is ignored");

    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [self tabs];
    [self.window makeKeyAndVisible];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(themeDidChange)
                                                 name:YTThemeDidChangeNotification
                                               object:nil];
    return YES;
}

- (UITabBarController *)tabs {
    UIBarStyle barStyle = YTSetting(YTDarkThemeKey) ? UIBarStyleBlack : UIBarStyleDefault;
    NSArray *screens = @[
        [[YTSearchViewController alloc] init], [[YTSubscriptionsViewController alloc] init],
        [[YTLibraryViewController alloc] init], [[YTSettingsViewController alloc] init]
    ];
    NSArray *titles = @[ @"Search", @"Subscriptions", @"Library", @"Settings" ];
    NSMutableArray *navigations = [NSMutableArray array];
    [screens enumerateObjectsUsingBlock:^(UIViewController *screen, NSUInteger index, BOOL *stop) {
        screen.navigationItem.title = titles[index];
        UINavigationController *navigation = [[UINavigationController alloc] initWithRootViewController:screen];
        navigation.navigationBar.barStyle = barStyle;
        // Titles only: iOS 9 has no public icons for these, and text is clear.
        navigation.tabBarItem = [[UITabBarItem alloc] initWithTitle:titles[index] image:nil tag:(NSInteger)index];
        [navigation.tabBarItem setTitleTextAttributes:@{ NSFontAttributeName : [UIFont systemFontOfSize:17] }
                                             forState:UIControlStateNormal];
        navigation.tabBarItem.titlePositionAdjustment = UIOffsetMake(0, -12);
        [navigations addObject:navigation];
    }];
    UITabBarController *tabs = [[UITabBarController alloc] init];
    tabs.viewControllers = navigations;
    tabs.tabBar.barStyle = barStyle;
    return tabs;
}

/// Makes all screens anew, in the new colours, and returns to the settings.
- (void)themeDidChange {
    UITabBarController *tabs = [self tabs];
    tabs.selectedIndex = tabs.viewControllers.count - 1;
    self.window.rootViewController = tabs;
}

/// Opens links such as oldtube://youtu.be/<id>, or any YouTube link with "oldtube:" before it.
- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url options:(NSDictionary<NSString *, id> *)options {
    NSString *videoID = YTVideoIDFromText(url.absoluteString.stringByRemovingPercentEncoding);
    if (!videoID) return NO;
    YTVideo *video = [[YTVideo alloc] init];
    video.videoID = videoID;
    UITabBarController *tabs = (UITabBarController *)self.window.rootViewController;
    // Closes any video that is playing, in whichever tab.
    for (UINavigationController *navigation in tabs.viewControllers) [navigation popToRootViewControllerAnimated:NO];
    tabs.selectedIndex = 0;
    UINavigationController *navigation = tabs.viewControllers.firstObject;
    [navigation.viewControllers.firstObject watchVideos:@[ video ] from:0];
    return YES;
}

@end
