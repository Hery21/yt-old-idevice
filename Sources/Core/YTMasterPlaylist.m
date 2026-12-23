#import "YTMasterPlaylist.h"

static NSString *const VariantTag = @"#EXT-X-STREAM-INF:";

/// The value of a variant's attribute, without quotes. Nil if it is missing.
static NSString *Attribute(NSString *line, NSString *name) {
    NSString *pattern = [NSString stringWithFormat:@"(?<=[:,]%@=)(\"[^\"]*\"|[^,]*)", name];
    NSRange range = [line rangeOfString:pattern options:NSRegularExpressionSearch];
    if (range.location == NSNotFound) return nil;
    NSCharacterSet *quotes = [NSCharacterSet characterSetWithCharactersInString:@"\""];
    return [[line substringWithRange:range] stringByTrimmingCharactersInSet:quotes];
}

static NSArray *Lines(NSString *playlist) {
    if (![playlist hasPrefix:@"#EXTM3U"]) return nil;
    return [[playlist stringByReplacingOccurrencesOfString:@"\r\n" withString:@"\n"] componentsSeparatedByString:@"\n"];
}

/// The variant's quality, such as 720. 0 if the iPad cannot play it.
static NSInteger PlayableQuality(NSString *variant) {
    NSArray *codecs = [Attribute(variant, @"CODECS") componentsSeparatedByString:@","];
    if ([codecs count] == 0) return 0;
    for (NSString *codec in codecs) {
        if (![codec hasPrefix:@"avc1."] && ![codec hasPrefix:@"mp4a."]) return 0;
    }
    NSArray *size = [Attribute(variant, @"RESOLUTION") componentsSeparatedByString:@"x"];
    if ([size count] != 2) return 0;
    double width = [[size objectAtIndex:0] doubleValue], height = [[size objectAtIndex:1] doubleValue];
    // The height the video would have in 16:9: a wide film of 1920 x 818 is "1080p" as well.
    NSInteger quality = lround(MAX(MIN(width, height), MAX(width, height) * 9 / 16));
    BOOL highFrameRate = [Attribute(variant, @"FRAME-RATE") doubleValue] > 30;
    return quality <= (highFrameRate ? 720 : 1080) ? quality : 0;
}

NSArray *YTPlaylistQualities(NSString *playlist) {
    NSMutableSet *qualities = [NSMutableSet set];
    for (NSString *line in Lines(playlist)) {
        NSInteger quality = [line hasPrefix:VariantTag] ? PlayableQuality(line) : 0;
        if (quality) [qualities addObject:[NSNumber numberWithInteger:quality]];
    }
    NSSortDescriptor *bestFirst = [NSSortDescriptor sortDescriptorWithKey:@"self" ascending:NO];
    return [[qualities allObjects] sortedArrayUsingDescriptors:@[ bestFirst ]];
}

/// Leaves only one of several sound tracks, and makes it the default.
static NSArray *LinesWithOneSound(NSArray *lines, NSString *audioTrackID) {
    NSString *trackName = @"YT-EXT-AUDIO-CONTENT-ID";
    NSMutableArray *kept = [NSMutableArray array];
    BOOL found = NO;
    for (NSString *line in lines) {
        NSString *track = [line hasPrefix:@"#EXT-X-MEDIA:"] ? Attribute(line, trackName) : nil;
        if (!track) {
            [kept addObject:line];
        } else if ([track isEqualToString:audioTrackID]) {
            found = YES;
            NSString *chosen = [line stringByReplacingOccurrencesOfString:@"DEFAULT=NO" withString:@"DEFAULT=YES"];
            [kept addObject:[chosen stringByReplacingOccurrencesOfString:@"AUTOSELECT=NO" withString:@"AUTOSELECT=YES"]];
        }
    }
    return found ? kept : lines;
}

NSString *YTFilteredMasterPlaylist(NSString *playlist, NSInteger quality, NSString *audioTrackID) {
    NSMutableArray *kept = [NSMutableArray array];
    NSUInteger variantCount = 0;
    NSEnumerator *lines = [LinesWithOneSound(Lines(playlist), audioTrackID) objectEnumerator];
    for (NSString *line = [lines nextObject]; line; line = [lines nextObject]) {
        if (![line hasPrefix:VariantTag]) {
            [kept addObject:line];
            continue;
        }
        NSString *uri = [lines nextObject];
        NSInteger variantQuality = PlayableQuality(line);
        if ([uri length] == 0 || !variantQuality || (quality && quality != variantQuality)) continue;
        [kept addObject:line];
        [kept addObject:uri];
        variantCount++;
    }
    return variantCount ? [kept componentsJoinedByString:@"\n"] : nil;
}
