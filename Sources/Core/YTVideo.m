#import "YTVideo.h"

@implementation YTVideo

@synthesize videoID = _videoID;
@synthesize title = _title;
@synthesize channel = _channel;
@synthesize channelID = _channelID;
@synthesize length = _length;
@synthesize details = _details;
@synthesize published = _published;

- (NSURL *)thumbnailURL {
    return [NSURL URLWithString:[NSString stringWithFormat:@"https://i.ytimg.com/vi/%@/mqdefault.jpg", self.videoID]];
}

@end
