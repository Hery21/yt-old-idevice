#import <Foundation/Foundation.h>

/// A video as it appears in a list. Everything but the ID may be nil.
@interface YTVideo : NSObject {
  @private
    NSString *_videoID;
    NSString *_title;
    NSString *_channel;
    NSString *_channelID;
    NSString *_length;
    NSString *_details;
    NSDate *_published;
}

@property (nonatomic, copy) NSString *videoID;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *channel;
@property (nonatomic, copy) NSString *channelID;
/// Such as "10:35".
@property (nonatomic, copy) NSString *length;
/// Such as "23M views · 12 years ago".
@property (nonatomic, copy) NSString *details;

/// Only known for videos from a feed.
@property (nonatomic, copy) NSDate *published;

/// A 16:9 picture, 320 x 180.
- (NSURL *)thumbnailURL;

@end
