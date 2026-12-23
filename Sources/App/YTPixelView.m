#import "YTPixelView.h"

@interface YTPixelView ()
@property (nonatomic) CGSize drawnSize;
@end

static void FreePixels(void *info, const void *data, size_t size) {
    free((void *)data);
}

/// Takes over the canvas's memory.
static CGImageRef CreateImage(YTCanvas canvas) CF_RETURNS_RETAINED {
    size_t bytesPerRow = (size_t)canvas.width * 4;
    CGDataProviderRef provider = CGDataProviderCreateWithData(NULL, canvas.pixels, bytesPerRow * (size_t)canvas.height, FreePixels);
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    // Every pixel is either opaque or empty, so the colours count as premultiplied.
    CGImageRef image = CGImageCreate((size_t)canvas.width, (size_t)canvas.height, 8, 32, bytesPerRow, colorSpace,
                                     (CGBitmapInfo)kCGImageAlphaPremultipliedLast, provider, NULL, false, kCGRenderingIntentDefault);
    CGColorSpaceRelease(colorSpace);
    CGDataProviderRelease(provider);
    return image;
}

@implementation YTPixelView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.layer.magnificationFilter = kCAFilterNearest;
        self.opaque = NO;
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (!CGSizeEqualToSize(self.bounds.size, self.drawnSize)) [self redraw];
}

- (void)redraw {
    self.drawnSize = self.bounds.size;
    if (!self.draw || CGRectIsEmpty(self.bounds)) return;
    YTCanvas canvas = YTCanvasMake((int)YTArtPixels(self.bounds.size.width), (int)YTArtPixels(self.bounds.size.height));
    self.draw(canvas);
    CGImageRef image = CreateImage(canvas);
    self.layer.contents = (__bridge id)image;
    CGImageRelease(image);
}

@end
