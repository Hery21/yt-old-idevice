#import "YTInnerTube.h"

#import "YTJSON.h"

NSString *const YTInnerTubeErrorDomain = @"YTInnerTubeErrorDomain";

// Keep both clients in step with yt-dlp (yt_dlp/extractor/youtube/_base.py).
static NSDictionary *BuiltInClients(void) {
    NSString *visionOSAgent = @"Mozilla/5.0 (Macintosh; Intel Mac OS X 15_7_3) AppleWebKit/605.1.15 "
                              @"(KHTML, like Gecko) Version/26.0 Safari/605.1.15";
    NSString *mobileSiteAgent = @"Mozilla/5.0 (iPad; CPU OS 16_7_10 like Mac OS X) AppleWebKit/605.1.15 "
                                @"(KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1";
    return @{
        @"player" : @{
            @"id" : @"101",
            @"userAgent" : visionOSAgent,
            @"client" : @{
                @"clientName" : @"VISIONOS",
                @"clientVersion" : @"1.02",
                @"deviceMake" : @"Apple",
                @"deviceModel" : @"RealityDevice17,1",
                @"osName" : @"visionOS",
                @"osVersion" : @"26.5.23O471",
                @"userAgent" : visionOSAgent,
                @"hl" : @"en",
                @"gl" : @"US",
            },
        },
        @"lists" : @{
            @"id" : @"2",
            @"userAgent" : mobileSiteAgent,
            @"client" : @{ @"clientName" : @"MWEB", @"clientVersion" : @"2.20260708.05.00", @"hl" : @"en", @"gl" : @"US" },
        },
    };
}

static NSDictionary *replacedClients = nil;

/// `role` is "player" or "lists".
static NSDictionary *Client(NSString *role) {
    return [replacedClients objectForKey:role] ?: [BuiltInClients() objectForKey:role];
}

static BOOL IsUsable(NSDictionary *client) {
    Class string = [NSString class];
    return YTValueAt(client, @"id", string) && YTValueAt(client, @"userAgent", string) &&
           YTValueAt(client, @"client.clientName", string) && YTValueAt(client, @"client.clientVersion", string);
}

BOOL YTUseClients(NSData *file) {
    NSDictionary *json = file ? YTJSONObject(file, NULL) : @{};
    NSMutableDictionary *clients = [NSMutableDictionary dictionary];
    for (NSString *role in @[ @"player", @"lists" ]) {
        id client = [json objectForKey:role];
        if (client && !IsUsable(client)) return NO;
        [clients setValue:client forKey:role];
    }
    if (file && [clients count] == 0) return NO;
    replacedClients = [clients copy];
    return YES;
}

NSString *YTPlayerUserAgent(void) {
    return [Client(@"player") objectForKey:@"userAgent"];
}

static NSURLRequest *Request(NSString *role, NSString *endpoint, NSString *visitorData, NSDictionary *parameters) {
    NSString *clientID = [Client(role) objectForKey:@"id"];
    NSMutableDictionary *client = [NSMutableDictionary dictionaryWithDictionary:[Client(role) objectForKey:@"client"]];
    [client setValue:visitorData forKey:@"visitorData"];
    NSMutableDictionary *body = [NSMutableDictionary dictionaryWithDictionary:parameters];
    [body setValue:@{ @"client" : client } forKey:@"context"];

    NSString *url = [NSString stringWithFormat:@"https://youtubei.googleapis.com/youtubei/v1/%@?prettyPrint=false", endpoint];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url]];
    [request setHTTPMethod:@"POST"];
    [request setHTTPBody:[NSJSONSerialization dataWithJSONObject:body options:0 error:NULL]];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:[Client(role) objectForKey:@"userAgent"] forHTTPHeaderField:@"User-Agent"];
    [request setValue:clientID forHTTPHeaderField:@"X-YouTube-Client-Name"];
    [request setValue:[client objectForKey:@"clientVersion"] forHTTPHeaderField:@"X-YouTube-Client-Version"];
    if (visitorData) [request setValue:visitorData forHTTPHeaderField:@"X-Goog-Visitor-Id"];
    return request;
}

NSURLRequest *YTVisitorRequest(void) {
    return Request(@"player", @"visitor_id", nil, @{});
}

NSURLRequest *YTPlayerRequest(NSString *videoID, NSString *visitorData) {
    return Request(@"player", @"player", visitorData, @{
        @"videoId" : videoID,
        @"contentCheckOk" : [NSNumber numberWithBool:YES],
        @"racyCheckOk" : [NSNumber numberWithBool:YES],
    });
}

NSString *YTVisitorDataFromReply(NSData *reply, NSError **error) {
    NSDictionary *json = YTJSONObject(reply, error);
    NSString *visitorData = YTValueAt(json, @"responseContext.visitorData", [NSString class]);
    if (json && !visitorData && error) *error = YTError(@"YouTube sent no visitor ID");
    return visitorData;
}

static NSURLRequest *ListRequest(NSString *endpoint, NSDictionary *parameters) {
    return Request(@"lists", endpoint, nil, parameters);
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
