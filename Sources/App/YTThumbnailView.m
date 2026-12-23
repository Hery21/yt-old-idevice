#import "YTThumbnailView.h"

@interface YTThumbnailView ()
@property (nonatomic, strong) NSURLSessionDataTask *task;
@end

/// Draws the picture once, off the main thread. Otherwise iOS would decode it while scrolling.
static UIImage *DecodedImage(NSData *data) {
    UIImage *image = data ? [UIImage imageWithData:data] : nil;
    if (!image) return nil;
    UIGraphicsBeginImageContextWithOptions(image.size, YES, 1);
    [image drawAtPoint:CGPointZero];
    UIImage *decoded = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return decoded;
}

@implementation YTThumbnailView

+ (NSCache *)cache {
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        cache = [[NSCache alloc] init];
        cache.countLimit = 100; // About 23 MB at 320 x 180.
    });
    return cache;
}

- (void)setImageURL:(NSURL *)imageURL {
    _imageURL = [imageURL copy];
    [self.task cancel];
    self.task = nil;
    self.image = imageURL ? [[YTThumbnailView cache] objectForKey:imageURL] : nil;
    if (self.image || !imageURL) return;

    __weak typeof(self) weakSelf = self;
    self.task = [[NSURLSession sharedSession] dataTaskWithURL:imageURL
                                            completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        UIImage *image = DecodedImage(data);
        if (!image) return;
        [[YTThumbnailView cache] setObject:image forKey:imageURL];
        dispatch_async(dispatch_get_main_queue(), ^{
            // The cell may show another video by now.
            if ([weakSelf.imageURL isEqual:imageURL]) weakSelf.image = image;
        });
    }];
    [self.task resume];
}

@end
