#import <Foundation/Foundation.h>

/// One page of a list of videos.
@interface YTVideoPage : NSObject {
  @private
    NSArray *_videos;
    NSString *_continuation;
}

/// YTVideo objects, in YouTube's order.
@property (nonatomic, copy) NSArray *videos;
/// Asks YouTube for the next page. Nil on the last one.
@property (nonatomic, copy) NSString *continuation;

@end

/// Reads the videos from an InnerTube reply, wherever they are in it.
/// No videos is not an error; a reply that is not a JSON object is.
YTVideoPage *YTVideoPageFromReply(NSData *reply, NSError **error);
