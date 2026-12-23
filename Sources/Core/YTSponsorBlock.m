#import "YTSponsorBlock.h"

#import "YTJSON.h"

NSURL *YTSkipSegmentsURL(NSString *hashPrefix) {
    return [NSURL URLWithString:[NSString stringWithFormat:
        @"https://sponsor.ajay.app/api/skipSegments/%@"
        @"?categories=%%5B%%22sponsor%%22,%%22selfpromo%%22,%%22interaction%%22%%5D&actionType=skip", hashPrefix]];
}

NSArray *YTSkipSegmentsFromReply(NSData *reply, NSString *videoID) {
    NSMutableArray *segments = [NSMutableArray array];
    id videos = [reply length] ? [NSJSONSerialization JSONObjectWithData:reply options:0 error:NULL] : nil;
    if (![videos isKindOfClass:[NSArray class]]) return segments;
    for (id video in videos) {
        if (![YTValueAt(video, @"videoID", [NSString class]) isEqualToString:videoID]) continue;
        for (id item in YTValueAt(video, @"segments", [NSArray class])) {
            NSArray *segment = YTValueAt(item, @"segment", [NSArray class]);
            BOOL isSkip = [YTValueAt(item, @"actionType", [NSString class]) isEqualToString:@"skip"];
            if (isSkip && [segment count] == 2 && [[segment firstObject] isKindOfClass:[NSNumber class]] &&
                [[segment lastObject] isKindOfClass:[NSNumber class]]) {
                [segments addObject:segment];
            }
        }
    }
    return segments;
}

double YTSkipTarget(NSArray *segments, double time) {
    double target = -1;
    // Again after each jump, because parts can overlap. Each jump goes forward, so this ends.
    for (BOOL jumped = YES; jumped;) {
        jumped = NO;
        for (NSArray *segment in segments) {
            double end = [[segment lastObject] doubleValue];
            if ([[segment firstObject] doubleValue] <= time && time < end) {
                time = target = end;
                jumped = YES;
            }
        }
    }
    return target;
}
