#import "YTPlayback.h"

#import <CommonCrypto/CommonDigest.h>
#import <WebKit/WebKit.h>

#import "YTEmbed.h"
#import "YTLibrary.h"
#import "YTNetwork.h"
#import "YTSettings.h"
#import "YTSponsorBlock.h"
#import "YTVideo.h"

/// How long the player may take to answer before it gets its own controls back.
static const NSTimeInterval AnswerTime = 20;

static NSString *HashPrefix(NSString *videoID) {
    NSData *data = [videoID dataUsingEncoding:NSUTF8StringEncoding];
    unsigned char hash[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(data.bytes, (CC_LONG)data.length, hash);
    return [NSString stringWithFormat:@"%02x%02x", hash[0], hash[1]];
}

/// The web view keeps its message handler alive, so it gets this and not the playback.
@interface YTMessageHandler : NSObject <WKScriptMessageHandler>
@property (nonatomic, copy) void (^receive)(NSDictionary *message);
@end

@implementation YTMessageHandler

- (void)userContentController:(WKUserContentController *)controller didReceiveScriptMessage:(WKScriptMessage *)message {
    // Frames inside our page can send messages too.
    if (message.frameInfo.mainFrame && [message.body isKindOfClass:[NSDictionary class]]) self.receive(message.body);
}

@end

@interface YTPlayback () <WKNavigationDelegate>
@property (nonatomic, weak) id<YTPlaybackDelegate> delegate;
@property (nonatomic, strong) WKWebView *webView;
@property (nonatomic, readwrite) BOOL usesOurControls;
@property (nonatomic, readwrite) double position;
@property (nonatomic, readwrite) double duration;
@property (nonatomic, copy, readwrite) NSString *failure;
@property (nonatomic, copy, readwrite) NSString *qualityText;
@property (nonatomic) YTEmbedState state;
/// The player has answered.
@property (nonatomic) BOOL ready;
@property (nonatomic) BOOL stopped;
@property (nonatomic) BOOL crashedOnce;
@property (nonatomic, copy) NSArray *skipSegments;
@property (nonatomic) NSUInteger reports;
@end

@implementation YTPlayback

- (instancetype)initWithVideo:(YTVideo *)video delegate:(id<YTPlaybackDelegate>)delegate {
    self = [super init];
    if (!self) return nil;
    _video = video;
    _delegate = delegate;
    _speed = 1;
    _usesOurControls = YES;
    _state = YTEmbedUnstarted;
    _qualityText = YTEmbedQualityText(nil);

    YTMessageHandler *handler = [[YTMessageHandler alloc] init];
    __weak typeof(self) weakSelf = self;
    handler.receive = ^(NSDictionary *message) { [weakSelf receive:message]; };
    WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
    configuration.allowsInlineMediaPlayback = YES;
    configuration.requiresUserActionForMediaPlayback = NO;
    [configuration.userContentController addScriptMessageHandler:handler name:@"player"];
    _webView = [[WKWebView alloc] initWithFrame:CGRectZero configuration:configuration];
    _webView.scrollView.scrollEnabled = NO;
    _webView.navigationDelegate = self;
    return self;
}

- (UIView *)view {
    return self.webView;
}

- (void)start {
    [self log:[NSString stringWithFormat:@"iOS %@, video %@", [UIDevice currentDevice].systemVersion, self.video.videoID]];
    if (YTSetting(YTSkipSponsorsKey)) [self loadSkipSegments];
    self.position = [YTSharedLibrary() positionInVideo:self.video.videoID];
    [self load];
}

- (void)stop {
    [self record];
    self.stopped = YES;
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    [self.webView loadHTMLString:@"" baseURL:nil]; // Ends the sound at once, even if something still holds the view.
}

- (BOOL)isPlaying {
    return !self.failure && (self.state == YTEmbedPlaying || self.state == YTEmbedBuffering);
}

- (BOOL)isLoading {
    return !self.failure && !self.ready && self.usesOurControls;
}

- (void)log:(NSString *)line {
    // With a prefix, so that `idevicesyslog -m 'OT '` finds every line.
    NSLog(@"OT %@", line);
    [self.delegate playback:self log:line];
}

#pragma mark - The player

/// Loads the player at the present position.
- (void)load {
    NSURL *origin = YTEmbedOrigin([NSBundle mainBundle].bundleIdentifier);
    NSString *page = YTEmbedPage(self.video.videoID, self.position, self.usesOurControls, self.subtitles, origin);
    if (!page) return [self fail:@"This is not a video."];
    self.failure = nil;
    self.ready = NO;
    self.state = YTEmbedUnstarted;
    [self.webView loadHTMLString:page baseURL:origin];
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    if (self.usesOurControls) [self performSelector:@selector(giveUpOurControls) withObject:nil afterDelay:AnswerTime];
    [self.delegate playbackDidChange:self];
}

- (void)giveUpOurControls {
    [self log:@"The player does not answer, so it gets its own controls"];
    self.usesOurControls = NO;
    [self load];
}

- (void)fail:(NSString *)reason {
    if (self.stopped) return;
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    self.failure = reason;
    [self log:[@"FAILED: " stringByAppendingString:reason]];
    [self.delegate playbackDidChange:self];
}

- (void)run:(NSString *)script {
    if (self.ready) [self.webView evaluateJavaScript:script completionHandler:nil];
}

- (void)togglePlaying {
    if (self.failure) return [self load];
    if (!self.ready) return;
    BOOL playing = self.playing;
    [self run:playing ? @"pause()" : @"play()"];
    // Shown at once. The player's next report corrects it if needed.
    self.state = playing ? YTEmbedPaused : YTEmbedBuffering;
    [self.delegate playbackDidChange:self];
}

- (void)seekTo:(double)position {
    if (!self.ready) return;
    self.position = position;
    [self run:[NSString stringWithFormat:@"seek(%.1f)", position]];
    [self.delegate playbackDidChange:self];
}

- (void)setSpeed:(float)speed {
    _speed = speed;
    [self run:[NSString stringWithFormat:@"speed(%g)", speed]];
}

- (void)setSubtitles:(BOOL)subtitles {
    _subtitles = subtitles;
    [self load];
}

#pragma mark - Messages from the page

- (void)receive:(NSDictionary *)message {
    if (self.stopped) return;
    NSString *event = message[@"event"];
    if ([event isEqual:@"ready"]) {
        [NSObject cancelPreviousPerformRequestsWithTarget:self];
        self.ready = YES;
        [self log:@"The player is ready"];
        if (self.speed != 1) self.speed = self.speed;
        [self.delegate playbackDidChange:self];
    } else if ([event isEqual:@"error"]) {
        [self fail:YTEmbedProblem([message[@"code"] integerValue])];
    } else if ([event isEqual:@"state"]) {
        self.qualityText = YTEmbedQualityText(message[@"quality"]);
        [self playerIsAt:[message[@"time"] doubleValue] of:[message[@"duration"] doubleValue] state:[message[@"state"] intValue]];
        [self useTitle:message[@"title"] channel:message[@"channel"]];
    }
}

/// Twice a second, and after every change.
- (void)playerIsAt:(double)position of:(double)duration state:(YTEmbedState)state {
    if (state != self.state) [self log:[NSString stringWithFormat:@"%.0f s: state %d", position, state]];
    BOOL ended = state == YTEmbedEnded && self.state != YTEmbedEnded;
    self.state = state;
    // Before it has started, the player is at 0 and not yet where it was left.
    if (state == YTEmbedUnstarted || state == YTEmbedCued) return;
    self.position = position;
    self.duration = duration;
    [self.delegate playbackDidChange:self];

    double target = YTSkipTarget(self.skipSegments, position);
    if (target > 0 && state == YTEmbedPlaying) {
        [self log:[NSString stringWithFormat:@"Skipping from %.0f to %.0f s", position, target]];
        [self seekTo:target];
    }
    if (ended || ++self.reports % 30 == 0) [self record];
}

- (void)useTitle:(NSString *)title channel:(NSString *)channel {
    if ((self.video.title || !title.length) && (self.video.channel || !channel.length)) return;
    if (!self.video.title && title.length) self.video.title = title;
    if (!self.video.channel && channel.length) self.video.channel = channel;
    [self.delegate playbackDidLoad:self];
}

- (void)record {
    // A video that did not get to play keeps the position it had.
    if (self.stopped || self.position <= 0 || self.duration <= 0) return;
    [YTSharedLibrary() recordVideo:self.video position:self.position duration:self.duration];
}

- (void)loadSkipSegments {
    __weak typeof(self) weakSelf = self;
    NSURL *url = YTSkipSegmentsURL(HashPrefix(self.video.videoID));
    YTSend([NSURLRequest requestWithURL:url], ^(NSData *data, NSError *error) {
        if (data) weakSelf.skipSegments = YTSkipSegmentsFromReply(data, weakSelf.video.videoID);
        // The service answers 404 if no video with this prefix has any.
        [weakSelf log:[NSString stringWithFormat:@"Parts to skip: %lu%@", (unsigned long)weakSelf.skipSegments.count,
                                                 error ? [@", " stringByAppendingString:error.localizedDescription] : @""]];
    });
}

#pragma mark - Web view

- (void)webView:(WKWebView *)webView
    decidePolicyForNavigationAction:(WKNavigationAction *)action
                    decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    // Links in the player would replace our page, or open a window that we do not have.
    BOOL opensElsewhere = !action.targetFrame || (action.targetFrame.mainFrame && action.navigationType == WKNavigationTypeLinkActivated);
    decisionHandler(opensElsewhere ? WKNavigationActionPolicyCancel : WKNavigationActionPolicyAllow);
}

- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    if (error.code != NSURLErrorCancelled) [self fail:error.localizedDescription]; // Cancelled by loading it again.
}

/// iOS ends it when memory is short.
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)webView {
    if (self.stopped) return;
    [self log:@"The player has crashed"];
    if (self.crashedOnce) return [self fail:@"The player crashed twice. The iPad may be short of memory."];
    self.crashedOnce = YES;
    [self load];
}

@end
