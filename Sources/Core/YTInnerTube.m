#import "YTInnerTube.h"

#import "YTJSON.h"

NSString *const YTInnerTubeErrorDomain = @"YTInnerTubeErrorDomain";

// Keep in step with `mweb` in yt-dlp (yt_dlp/extractor/youtube/_base.py).
static NSDictionary *BuiltInClient(void) {
    return @{
        @"id" : @"2",
        @"userAgent" : @"Mozilla/5.0 (iPad; CPU OS 16_7_10 like Mac OS X) AppleWebKit/605.1.15 "
                       @"(KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1",
        @"client" : @{ @"clientName" : @"MWEB", @"clientVersion" : @"2.20260708.05.00", @"hl" : @"en", @"gl" : @"US" },
    };
}

static NSDictionary *replacedClient = nil;

BOOL YTUseClient(NSData *file) {
    NSDictionary *client = file ? YTJSONObject(file, NULL) : nil;
    for (NSString *path in @[ @"id", @"userAgent", @"client.clientName", @"client.clientVersion" ]) {
        if (file && !YTValueAt(client, path, [NSString class])) return NO;
    }
    replacedClient = [client copy];
    return YES;
}

static NSURLRequest *ListRequest(NSString *endpoint, NSDictionary *parameters) {
    NSDictionary *client = replacedClient ?: BuiltInClient();
    NSMutableDictionary *body = [NSMutableDictionary dictionaryWithDictionary:parameters];
    [body setValue:@{ @"client" : [client objectForKey:@"client"] } forKey:@"context"];

    NSString *url = [NSString stringWithFormat:@"https://youtubei.googleapis.com/youtubei/v1/%@?prettyPrint=false", endpoint];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url]];
    [request setHTTPMethod:@"POST"];
    [request setHTTPBody:[NSJSONSerialization dataWithJSONObject:body options:0 error:NULL]];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:[client objectForKey:@"userAgent"] forHTTPHeaderField:@"User-Agent"];
    [request setValue:[client objectForKey:@"id"] forHTTPHeaderField:@"X-YouTube-Client-Name"];
    [request setValue:YTValueAt(client, @"client.clientVersion", [NSString class]) forHTTPHeaderField:@"X-YouTube-Client-Version"];
    return request;
}

// The values of `params` are YouTube's own codes for a filter or a tab.

NSURLRequest *YTSearchRequest(NSString *query) {
    return ListRequest(@"search", @{ @"query" : query, @"params" : @"EgIQAQ==" });
}

NSURLRequest *YTChannelVideosRequest(NSString *channelID) {
    return ListRequest(@"browse", @{ @"browseId" : channelID, @"params" : @"EgZ2aWRlb3PyBgQKAjoA" });
}

NSURLRequest *YTChannelPlaylistsRequest(NSString *channelID) {
    return ListRequest(@"browse", @{ @"browseId" : channelID, @"params" : @"EglwbGF5bGlzdHPyBgQKAkIA" });
}

NSURLRequest *YTPlaylistRequest(NSString *playlistID) {
    return ListRequest(@"browse", @{ @"browseId" : [@"VL" stringByAppendingString:playlistID] });
}

NSURLRequest *YTRelatedVideosRequest(NSString *videoID) {
    return ListRequest(@"next", @{ @"videoId" : videoID });
}

NSURLRequest *YTNextPageRequest(NSURLRequest *request, NSString *continuation) {
    return ListRequest([[request URL] lastPathComponent], @{ @"continuation" : continuation });
}
