#import "YTAppDelegate.h"

#import "YTInnerTube.h"
#import "YTRootViewController.h"
#import "YTSettings.h"
#import "YTVideo.h"
#import "YTVideoID.h"

/// Can be put there over USB if YouTube stops accepting the built-in client. See the README.
static NSString *const ClientPath = @"/var/mobile/Media/OldTube/client.json";

@implementation YTAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    NSData *client = [NSData dataWithContentsOfFile:ClientPath];
    if (client) NSLog(@"OT client.json is %@", YTUseClient(client) ? @"in use" : @"unusable, so it is ignored");

    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    [self makeScreens];
    [self.window makeKeyAndVisible];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(makeScreens)
                                                 name:YTThemeDidChangeNotification
                                               object:nil];
    return YES;
}

/// Also after the theme has changed, because screens read its colours only once.
- (void)makeScreens {
    [(YTRootViewController *)self.window.rootViewController closeWatch];
    self.window.rootViewController = [[YTRootViewController alloc] init];
}

/// Opens links such as oldtube://youtu.be/<id>, or any YouTube link with "oldtube:" before it.
- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url options:(NSDictionary<NSString *, id> *)options {
    NSString *videoID = YTVideoIDFromText(url.absoluteString.stringByRemovingPercentEncoding);
    if (!videoID) return NO;
    YTVideo *video = [[YTVideo alloc] init];
    video.videoID = videoID;
    [(YTRootViewController *)self.window.rootViewController watchVideo:video];
    return YES;
}

@end
