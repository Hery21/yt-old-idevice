#import "YTEmbedView.h"

#import <WebKit/WebKit.h>

#import "YTEmbed.h"

@interface YTEmbedView () <WKNavigationDelegate>
@property (nonatomic, strong) WKWebView *webView;
@end

@implementation YTEmbedView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
    configuration.allowsInlineMediaPlayback = YES;
    configuration.requiresUserActionForMediaPlayback = NO;
    _webView = [[WKWebView alloc] initWithFrame:self.bounds configuration:configuration];
    _webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _webView.scrollView.scrollEnabled = NO;
    _webView.navigationDelegate = self;
    [self addSubview:_webView];
    return self;
}

- (void)loadVideo:(NSString *)videoID at:(double)start {
    self.log(@"Trying YouTube's own player");
    [self.webView loadHTMLString:YTEmbedPage(videoID, start) baseURL:YTEmbedOrigin([NSBundle mainBundle].bundleIdentifier)];
}

- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    self.log(@"YouTube's player has loaded");
}

- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    self.log([@"YouTube's player did not load: " stringByAppendingString:error.localizedDescription]);
}

- (void)webViewWebContentProcessDidTerminate:(WKWebView *)webView {
    self.log(@"YouTube's player has crashed");
}

@end
