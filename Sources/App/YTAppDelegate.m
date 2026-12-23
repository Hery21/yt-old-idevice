#import "YTAppDelegate.h"

#import <AVFoundation/AVFoundation.h>

#import "YTSearchViewController.h"

@implementation YTAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Play sound even when the iPad is set to silent.
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:NULL];

    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [[UINavigationController alloc]
        initWithRootViewController:[[YTSearchViewController alloc] init]];
    [self.window makeKeyAndVisible];
    return YES;
}

@end
