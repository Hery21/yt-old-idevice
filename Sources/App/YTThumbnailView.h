#import <UIKit/UIKit.h>

/// Shows a picture from the web. It is empty until the picture has arrived.
@interface YTThumbnailView : UIImageView
@property (nonatomic, copy) NSURL *imageURL;
@end
