#import "YTInnerTube.h"

#import "YTJSON.h"

NSString *const YTInnerTubeErrorDomain = @"YTInnerTubeErrorDomain";

// Keep both clients in step with yt-dlp (yt_dlp/extractor/youtube/_base.py).
NSString *const YTUserAgent = @"Mozilla/5.0 (Macintosh; Intel Mac OS X 15_7_3) AppleWebKit/605.1.15 "
                              @"(KHTML, like Gecko) Version/26.0 Safari/605.1.15";

static NSURLRequest *Request(NSString *endpoint, NSString *clientID, NSString *userAgent, NSDictionary *client,
                             NSDictionary *parameters) {
    NSMutableDictionary *body = [NSMutableDictionary dictionaryWithDictionary:parameters];
    [body setValue:@{ @"client" : client } forKey:@"context"];

    NSString *url = [NSString stringWithFormat:@"https://youtubei.googleapis.com/youtubei/v1/%@?prettyPrint=false", endpoint];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url]];
    [request setHTTPMethod:@"POST"];
    [request setHTTPBody:[NSJSONSerialization dataWithJSONObject:body options:0 error:NULL]];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:userAgent forHTTPHeaderField:@"User-Agent"];
    [request setValue:clientID forHTTPHeaderField:@"X-YouTube-Client-Name"];
    [request setValue:[client objectForKey:@"clientVersion"] forHTTPHeaderField:@"X-YouTube-Client-Version"];
    NSString *visitorData = [client objectForKey:@"visitorData"];
    if (visitorData) [request setValue:visitorData forHTTPHeaderField:@"X-Goog-Visitor-Id"];
    return request;
}

static NSURLRequest *VisionOSRequest(NSString *endpoint, NSString *visitorData, NSDictionary *parameters) {
    NSMutableDictionary *client = [NSMutableDictionary dictionaryWithDictionary:@{
        @"clientName" : @"VISIONOS",
        @"clientVersion" : @"1.02",
        @"deviceMake" : @"Apple",
        @"deviceModel" : @"RealityDevice17,1",
        @"osName" : @"visionOS",
        @"osVersion" : @"26.5.23O471",
        @"userAgent" : YTUserAgent,
        @"hl" : @"en",
        @"gl" : @"US",
    }];
    [client setValue:visitorData forKey:@"visitorData"];
    return Request(endpoint, @"101", YTUserAgent, client, parameters);
}

static NSURLRequest *MobileSiteRequest(NSString *endpoint, NSDictionary *parameters) {
    NSDictionary *client = @{
        @"clientName" : @"MWEB",
        @"clientVersion" : @"2.20260708.05.00",
        @"hl" : @"en",
        @"gl" : @"US",
    };
    NSString *userAgent = @"Mozilla/5.0 (iPad; CPU OS 16_7_10 like Mac OS X) AppleWebKit/605.1.15 "
                          @"(KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1";
    return Request(endpoint, @"2", userAgent, client, parameters);
}

NSURLRequest *YTVisitorRequest(void) {
    return VisionOSRequest(@"visitor_id", nil, @{});
}

NSURLRequest *YTPlayerRequest(NSString *videoID, NSString *visitorData) {
    return VisionOSRequest(@"player", visitorData, @{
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

NSURLRequest *YTSearchRequest(NSString *query) {
    // The value of `params` is YouTube's own code for its "Type: Video" filter.
    return MobileSiteRequest(@"search", @{ @"query" : query, @"params" : @"EgIQAQ==" });
}

NSURLRequest *YTNextSearchPageRequest(NSString *continuation) {
    return MobileSiteRequest(@"search", @{ @"continuation" : continuation });
}
