#import "YTLabel.h"

#import "YTSettings.h"

/// A pixel font at the size where one of its pixels is one art pixel. Letters that it lacks come from the regular
/// Galmuri, which has far more, and then from iOS.
static UIFont *PixelFont(NSString *name, CGFloat size) {
    UIFontDescriptor *more = [UIFontDescriptor fontDescriptorWithName:@"Galmuri11-Regular" size:24];
    UIFontDescriptor *descriptor = [UIFontDescriptor
        fontDescriptorWithFontAttributes:@{ UIFontDescriptorNameAttribute : name, UIFontDescriptorCascadeListAttribute : @[ more ] }];
    return [UIFont fontWithDescriptor:descriptor size:size];
}

UIFont *YTTitleFont(void) {
    return PixelFont(@"Galmuri11-Bold", 24);
}

UIFont *YTQuietFont(void) {
    return PixelFont(@"Galmuri9-Regular", 20);
}

UIFont *YTSmallTitleFont(void) {
    return PixelFont(@"Galmuri11-Bold", 18);
}

UIFont *YTSmallQuietFont(void) {
    return PixelFont(@"Galmuri9-Regular", 15);
}

@implementation YTLabel

+ (instancetype)labelWithFont:(UIFont *)font color:(YTColor)color {
    YTLabel *label = [[self alloc] init];
    label.font = font;
    label.textColor = YTUIColor(color);
    return label;
}

- (void)drawTextInRect:(CGRect)rect {
    CGContextSetShouldAntialias(UIGraphicsGetCurrentContext(), NO);
    [super drawTextInRect:rect];
}

@end
