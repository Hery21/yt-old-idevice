#import "YTInnerTube.h"

NSString *const YTInnerTubeErrorDomain = @"YTInnerTubeErrorDomain";

// Keep in step with the `visionos` client in yt-dlp (yt_dlp/extractor/youtube/_base.py).
NSString *const YTUserAgent = @"Mozilla/5.0 (Macintosh; Intel Mac OS X 15_7_3) AppleWebKit/605.1.15 "
                              @"(KHTML, like Gecko) Version/26.0 Safari/605.1.15";
static NSString *const ClientID = @"101";
static NSString *const ClientName = @"VISIONOS";
static NSString *const ClientVersion = @"1.02";

static NSURLRequest *Request(NSString *endpoint, NSString *visitorData, NSDictionary *parameters) {
    NSMutableDictionary *client = [NSMutableDictionary dictionaryWithDictionary:@{
        @"clientName" : ClientName,
        @"clientVersion" : ClientVersion,
        @"deviceMake" : @"Apple",
        @"deviceModel" : @"RealityDevice17,1",
        @"osName" : @"visionOS",
        @"osVersion" : @"26.5.23O471",
        @"userAgent" : YTUserAgent,
        @"hl" : @"en",
        @"gl" : @"US",
    }];
    [client setValue:visitorData forKey:@"visitorData"];
    NSMutableDictionary *body = [NSMutableDictionary dictionaryWithDictionary:parameters];
    [body setValue:@{ @"client" : client } forKey:@"context"];

    NSString *url = [NSString stringWithFormat:@"https://youtubei.googleapis.com/youtubei/v1/%@?prettyPrint=false", endpoint];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url]];
    [request setHTTPMethod:@"POST"];
    [request setHTTPBody:[NSJSONSerialization dataWithJSONObject:body options:0 error:NULL]];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:YTUserAgent forHTTPHeaderField:@"User-Agent"];
    [request setValue:ClientID forHTTPHeaderField:@"X-YouTube-Client-Name"];
    [request setValue:ClientVersion forHTTPHeaderField:@"X-YouTube-Client-Version"];
    [request setValue:visitorData forHTTPHeaderField:@"X-Goog-Visitor-Id"];
    return request;
}

NSURLRequest *YTVisitorRequest(void) {
    return Request(@"visitor_id", nil, @{});
}

NSURLRequest *YTPlayerRequest(NSString *videoID, NSString *visitorData) {
    return Request(@"player", visitorData, @{
        @"videoId" : videoID,
        @"contentCheckOk" : [NSNumber numberWithBool:YES],
        @"racyCheckOk" : [NSNumber numberWithBool:YES],
    });
}

/// The string at `parent.child` in a JSON object. Nil if anything on the way has another type.
static NSString *StringAt(NSData *json, NSString *parent, NSString *child) {
    id value = [json length] ? [NSJSONSerialization JSONObjectWithData:json options:0 error:NULL] : nil;
    for (NSString *key in @[ parent, child ]) {
        value = [value isKindOfClass:[NSDictionary class]] ? [value objectForKey:key] : nil;
    }
    return [value isKindOfClass:[NSString class]] ? value : nil;
}

static void SetError(NSError **error, NSString *description) {
    if (!error) return;
    *error = [NSError errorWithDomain:YTInnerTubeErrorDomain code:1 userInfo:@{ NSLocalizedDescriptionKey : description }];
}

NSString *YTVisitorDataFromReply(NSData *reply, NSError **error) {
    NSString *visitorData = StringAt(reply, @"responseContext", @"visitorData");
    if (!visitorData) SetError(error, @"YouTube sent no visitor ID");
    return visitorData;
}

NSURL *YTPlaylistURLFromPlayerReply(NSData *reply, NSError **error) {
    NSString *status = StringAt(reply, @"playabilityStatus", @"status");
    if (![status isEqualToString:@"OK"]) {
        NSString *reason = StringAt(reply, @"playabilityStatus", @"reason");
        SetError(error, [NSString stringWithFormat:@"%@: %@", status ?: @"Unexpected reply", reason ?: @"no reason given"]);
        return nil;
    }
    NSString *url = StringAt(reply, @"streamingData", @"hlsManifestUrl");
    if (!url) SetError(error, @"YouTube sent no HLS playlist");
    return url ? [NSURL URLWithString:url] : nil;
}

NSURLRequest *YTSearchRequest(NSString *query) {
    return nil;
}

NSURLRequest *YTNextSearchPageRequest(NSString *continuation) {
    return nil;
}
