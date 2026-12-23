#import "YTVideoPage.h"

#import "YTInnerTube.h"
#import "YTVideo.h"

@implementation YTVideoPage

@synthesize videos = _videos;
@synthesize continuation = _continuation;

@end

/// The value at a dotted path of keys. Nil unless it is there and of class `type`.
static id ValueAt(id json, NSString *path, Class type) {
    for (NSString *key in [path componentsSeparatedByString:@"."]) {
        json = [json isKindOfClass:[NSDictionary class]] ? [json objectForKey:key] : nil;
    }
    return [json isKindOfClass:type] ? json : nil;
}

/// YouTube sends text as a list of runs, each with its own style and link.
static NSString *TextAt(id json, NSString *key) {
    NSMutableString *text = [NSMutableString string];
    for (id run in ValueAt(json, [key stringByAppendingString:@".runs"], [NSArray class])) {
        [text appendString:ValueAt(run, @"text", [NSString class]) ?: @""];
    }
    return [text length] ? text : nil;
}

static YTVideo *VideoFrom(id renderer) {
    NSString *videoID = ValueAt(renderer, @"videoId", [NSString class]);
    if (!videoID) return nil;

    NSMutableArray *details = [NSMutableArray array];
    for (NSString *key in @[ @"shortViewCountText", @"publishedTimeText" ]) {
        NSString *text = TextAt(renderer, key);
        if (text) [details addObject:text];
    }
    NSArray *channelRuns = ValueAt(renderer, @"shortBylineText.runs", [NSArray class]);

    YTVideo *video = [[YTVideo alloc] init];
    video.videoID = videoID;
    video.title = TextAt(renderer, @"headline");
    video.channel = TextAt(renderer, @"shortBylineText");
    video.channelID = ValueAt([channelRuns firstObject], @"navigationEndpoint.browseEndpoint.browseId", [NSString class]);
    video.length = TextAt(renderer, @"lengthText");
    video.details = [details count] ? [details componentsJoinedByString:@" · "] : nil;
    return video;
}

/// Searches the whole reply, because YouTube moves its lists around but keeps their items.
static void Collect(id json, NSMutableArray *videos, YTVideoPage *page) {
    if ([json isKindOfClass:[NSArray class]]) {
        for (id item in json) Collect(item, videos, page);
        return;
    }
    if (![json isKindOfClass:[NSDictionary class]]) return;

    YTVideo *video = VideoFrom([json objectForKey:@"videoWithContextRenderer"]);
    if (video) [videos addObject:video];
    NSString *token = ValueAt(json, @"continuationItemRenderer.continuationEndpoint.continuationCommand.token", [NSString class]);
    if (token) page.continuation = token;
    for (id key in json) Collect([json objectForKey:key], videos, page);
}

YTVideoPage *YTVideoPageFromReply(NSData *reply, NSError **error) {
    id json = [reply length] ? [NSJSONSerialization JSONObjectWithData:reply options:0 error:NULL] : nil;
    if (![json isKindOfClass:[NSDictionary class]]) {
        if (error) {
            *error = [NSError errorWithDomain:YTInnerTubeErrorDomain
                                         code:1
                                     userInfo:@{ NSLocalizedDescriptionKey : @"YouTube sent an unexpected reply" }];
        }
        return nil;
    }
    YTVideoPage *page = [[YTVideoPage alloc] init];
    NSMutableArray *videos = [NSMutableArray array];
    Collect(json, videos, page);
    page.videos = videos;
    return page;
}
