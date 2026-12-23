#import "YTPlayerInfo.h"

#import "YTJSON.h"

@implementation YTCaptionTrack
@synthesize name = _name;
@synthesize URL = _URL;
@end

@implementation YTPlayerInfo
@synthesize playlistURL = _playlistURL;
@synthesize audioTrackID = _audioTrackID;
@synthesize title = _title;
@synthesize channel = _channel;
@synthesize channelID = _channelID;
@synthesize captions = _captions;
@end

/// Whether a format's `xtags` say that it is the original sound and not a dub.
/// They are pairs of names and values, as a protobuf in URL-safe Base64.
static BOOL IsOriginal(NSString *xtags) {
    NSString *base64 = [xtags stringByReplacingOccurrencesOfString:@"-" withString:@"+"];
    base64 = [base64 stringByReplacingOccurrencesOfString:@"_" withString:@"/"];
    base64 = [base64 stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"="]];
    base64 = [base64 stringByPaddingToLength:([base64 length] + 3) / 4 * 4 withString:@"=" startingAtIndex:0];
    NSData *tags = base64 ? [[NSData alloc] initWithBase64EncodedString:base64 options:0] : nil;
    // Each name and value follows a byte for its field and one for its length.
    NSData *pair = [@"acont\x12\x08original" dataUsingEncoding:NSUTF8StringEncoding];
    return tags && [tags rangeOfData:pair options:0 range:NSMakeRange(0, [tags length])].location != NSNotFound;
}

static NSString *OriginalAudioTrackID(NSDictionary *json) {
    NSString *defaultTrack = nil;
    for (id format in YTValueAt(json, @"streamingData.adaptiveFormats", [NSArray class])) {
        NSString *track = YTValueAt(format, @"audioTrack.id", [NSString class]);
        if (!track) continue;
        if (IsOriginal(YTValueAt(format, @"xtags", [NSString class]))) return track;
        if ([YTValueAt(format, @"audioTrack.audioIsDefault", [NSNumber class]) boolValue]) defaultTrack = track;
    }
    return defaultTrack;
}

static NSArray *Captions(NSDictionary *json) {
    NSMutableArray *captions = [NSMutableArray array];
    for (id item in YTValueAt(json, @"captions.playerCaptionsTracklistRenderer.captionTracks", [NSArray class])) {
        NSString *url = YTValueAt(item, @"baseUrl", [NSString class]);
        if (!url) continue;
        NSString *separator = [url rangeOfString:@"?"].location == NSNotFound ? @"?" : @"&";
        YTCaptionTrack *track = [[YTCaptionTrack alloc] init];
        track.name = YTTextAt(item, @"name") ?: @"Subtitles";
        track.URL = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@fmt=json3", url, separator]];
        [captions addObject:track];
    }
    return captions;
}

YTPlayerInfo *YTPlayerInfoFromReply(NSData *reply, NSError **error) {
    NSDictionary *json = YTJSONObject(reply, error);
    if (!json) return nil;

    NSString *status = YTValueAt(json, @"playabilityStatus.status", [NSString class]) ?: @"Unknown status";
    NSString *playlist = YTValueAt(json, @"streamingData.hlsManifestUrl", [NSString class]);
    NSString *problem = nil;
    if (![status isEqualToString:@"OK"]) {
        NSString *reason = YTValueAt(json, @"playabilityStatus.reason", [NSString class]);
        problem = [NSString stringWithFormat:@"%@: %@", status, reason ?: @"no reason given"];
    } else if (!playlist) {
        problem = @"YouTube sent no HLS playlist";
    }
    if (problem) {
        if (error) *error = YTError(problem);
        return nil;
    }

    YTPlayerInfo *info = [[YTPlayerInfo alloc] init];
    info.playlistURL = [NSURL URLWithString:playlist];
    info.audioTrackID = OriginalAudioTrackID(json);
    info.title = YTValueAt(json, @"videoDetails.title", [NSString class]);
    info.channel = YTValueAt(json, @"videoDetails.author", [NSString class]);
    info.channelID = YTValueAt(json, @"videoDetails.channelId", [NSString class]);
    info.captions = Captions(json);
    return info;
}
