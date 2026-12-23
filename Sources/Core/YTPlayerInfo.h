#import <Foundation/Foundation.h>

/// Subtitles in one language.
@interface YTCaptionTrack : NSObject {
  @private
    NSString *_name;
    NSURL *_URL;
}
@property (nonatomic, copy) NSString *name;
/// Leads to a file that YTCuesFromData reads.
@property (nonatomic, copy) NSURL *URL;
@end

/// What YouTube's player says about a video. Everything but the playlist may be nil.
@interface YTPlayerInfo : NSObject {
  @private
    NSURL *_playlistURL;
    NSString *_audioTrackID;
    NSString *_title;
    NSString *_channel;
    NSString *_channelID;
    NSArray *_captions;
}
/// The HLS master playlist. It contains the user's IP address: never log it.
@property (nonatomic, copy) NSURL *playlistURL;
/// The original sound of a video that has dubs.
@property (nonatomic, copy) NSString *audioTrackID;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *channel;
@property (nonatomic, copy) NSString *channelID;
/// YTCaptionTrack objects.
@property (nonatomic, copy) NSArray *captions;
@end

/// If YouTube refuses the video, `error` holds its reason.
YTPlayerInfo *YTPlayerInfoFromReply(NSData *reply, NSError **error);
