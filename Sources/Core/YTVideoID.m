#import "YTVideoID.h"

NSString *YTVideoIDFromText(NSString *text) {
    if (!text) return nil;
    NSString *pattern = @"(?:youtu\\.be/|youtube\\.com/(?:shorts/|live/|embed/|watch\\?(?:\\S*&)?v=))"
                        @"([A-Za-z0-9_-]{11})(?![A-Za-z0-9_-])";
    NSRegularExpression *expression = [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:NULL];
    NSTextCheckingResult *match = [expression firstMatchInString:text options:0 range:NSMakeRange(0, [text length])];
    return match ? [text substringWithRange:[match rangeAtIndex:1]] : nil;
}
