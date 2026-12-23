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

static BOOL IsPlayable(NSString *variant, NSInteger maxHeight) {
    NSArray *codecs = [Attribute(variant, @"CODECS") componentsSeparatedByString:@","];
    if ([codecs count] == 0) return NO;
    for (NSString *codec in codecs) {
        if (![codec hasPrefix:@"avc1."] && ![codec hasPrefix:@"mp4a."]) return NO;
    }
    NSArray *size = [Attribute(variant, @"RESOLUTION") componentsSeparatedByString:@"x"];
    if ([size count] != 2) return NO;
    // The short side, so that portrait video counts as "720p" too.
    NSInteger height = MIN([[size objectAtIndex:0] integerValue], [[size objectAtIndex:1] integerValue]);
    BOOL highFrameRate = [Attribute(variant, @"FRAME-RATE") doubleValue] > 30;
    return height <= (highFrameRate ? MIN(maxHeight, 720) : maxHeight);
}

NSString *YTFilteredMasterPlaylist(NSString *playlist, NSInteger maxHeight) {
    if (![playlist hasPrefix:@"#EXTM3U"]) return nil;

    NSMutableArray *kept = [NSMutableArray array];
    NSUInteger variantCount = 0;
    NSString *unixPlaylist = [playlist stringByReplacingOccurrencesOfString:@"\r\n" withString:@"\n"];
    NSEnumerator *lines = [[unixPlaylist componentsSeparatedByString:@"\n"] objectEnumerator];
    for (NSString *line = [lines nextObject]; line; line = [lines nextObject]) {
        if (![line hasPrefix:VariantTag]) {
            [kept addObject:line];
            continue;
        }
        NSString *uri = [lines nextObject];
        if ([uri length] == 0 || !IsPlayable(line, maxHeight)) continue;
        [kept addObject:line];
        [kept addObject:uri];
        variantCount++;
    }
    return variantCount ? [kept componentsJoinedByString:@"\n"] : nil;
}
