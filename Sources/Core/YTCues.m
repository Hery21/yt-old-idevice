#import "YTCues.h"

#import "YTJSON.h"

@implementation YTCue
@synthesize start = _start;
@synthesize end = _end;
@synthesize text = _text;
@end

NSArray *YTCuesFromData(NSData *data) {
    NSArray *events = YTValueAt(YTJSONObject(data, NULL), @"events", [NSArray class]);
    if (!events) return nil;
    NSMutableArray *cues = [NSMutableArray array];
    for (id event in events) {
        NSMutableString *text = [NSMutableString string];
        for (id segment in YTValueAt(event, @"segs", [NSArray class])) {
            [text appendString:YTValueAt(segment, @"utf8", [NSString class]) ?: @""];
        }
        NSString *trimmed = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if ([trimmed length] == 0) continue; // Automatic subtitles have events that only break lines.
        YTCue *cue = [[YTCue alloc] init];
        cue.start = [YTValueAt(event, @"tStartMs", [NSNumber class]) doubleValue] / 1000;
        cue.end = cue.start + [YTValueAt(event, @"dDurationMs", [NSNumber class]) doubleValue] / 1000;
        cue.text = trimmed;
        [cues addObject:cue];
    }
    return cues;
}

NSString *YTCueTextAt(NSArray *cues, double time) {
    for (YTCue *cue in [cues reverseObjectEnumerator]) {
        if (cue.start <= time && time < cue.end) return cue.text;
    }
    return nil;
}
