#import <Foundation/Foundation.h>

/// A playlist as it appears in a list.
@interface YTPlaylist : NSObject {
  @private
    NSString *_playlistID;
    NSString *_title;
    NSURL *_thumbnailURL;
}
@property (nonatomic, copy) NSString *playlistID;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSURL *thumbnailURL;
@end

/// One page of a list of videos or playlists.
@interface YTVideoPage : NSObject {
  @private
    NSArray *_videos;
    NSArray *_playlists;
    NSString *_continuation;
}

/// YTVideo objects, in YouTube's order.
@property (nonatomic, copy) NSArray *videos;
/// YTPlaylist objects.
@property (nonatomic, copy) NSArray *playlists;
/// Asks YouTube for the next page. Nil on the last one.
@property (nonatomic, copy) NSString *continuation;

@end

/// Reads the videos and playlists from an InnerTube reply, wherever they are in it.
/// An empty page is not an error; a reply that is not a JSON object is.
YTVideoPage *YTVideoPageFromReply(NSData *reply, NSError **error);
