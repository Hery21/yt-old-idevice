#import "YTVideo.h"

@implementation YTVideo

@synthesize videoID = _videoID;
@synthesize title = _title;
@synthesize channel = _channel;
@synthesize channelID = _channelID;
@synthesize length = _length;
@synthesize details = _details;

- (NSURL *)thumbnailURL {
    return nil;
}

@end
