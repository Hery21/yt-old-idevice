#import "YTAppDelegate.h"

#import <AVFoundation/AVFoundation.h>

#import "YTPlayerViewController.h"

@implementation YTAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Play sound even when the iPad is set to silent.
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:NULL];

    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [[YTPlayerViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}

@end
