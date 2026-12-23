#import <UIKit/UIKit.h>

#import "YTArt.h"

// Everything on screen sits on a grid of art pixels, each 2 x 2 points.

/// Points for art pixels.
static inline CGFloat YTPoints(CGFloat artPixels) {
    return artPixels * 2;
}

/// Whole art pixels for points.
static inline CGFloat YTArtPixels(CGFloat points) {
    return floor(points / 2);
}

static inline CGRect YTArtRect(CGFloat x, CGFloat y, CGFloat width, CGFloat height) {
    return CGRectMake(x * 2, y * 2, width * 2, height * 2);
}

/// Shows pixel art, one canvas pixel for each art pixel.
@interface YTPixelView : UIControl
/// Draws into a transparent canvas of the view's size. Called again when that changes.
@property (nonatomic, copy) void (^draw)(YTCanvas canvas);
- (void)redraw;
@end
