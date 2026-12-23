#import <AVFoundation/AVFoundation.h>

@class YTCaptionTrack, YTPlayback, YTVideo;

@protocol YTPlaybackDelegate <NSObject>
/// The video's details, qualities or subtitles have become known.
- (void)playbackDidLoad:(YTPlayback *)playback;
/// The position or the state has changed. Often called.
- (void)playbackDidChange:(YTPlayback *)playback;
- (void)playback:(YTPlayback *)playback didFailWithError:(NSError *)error;
- (void)playbackDidEnd:(YTPlayback *)playback;
/// `text` is nil when no subtitle is to be shown.
- (void)playback:(YTPlayback *)playback showSubtitle:(NSString *)text;
- (void)playback:(YTPlayback *)playback log:(NSString *)line;
@end

/// Plays one video, from where it was left. It keeps the position in the history, shows the video on the
/// lock screen, skips sponsors if the user wants that, and gets new streams if the old ones stop working.
@interface YTPlayback : NSObject

- (instancetype)initWithVideo:(YTVideo *)video delegate:(id<YTPlaybackDelegate>)delegate;

@property (nonatomic, strong, readonly) AVPlayer *player;
/// Details that were missing are filled in when the video has loaded.
@property (nonatomic, strong, readonly) YTVideo *video;

@property (nonatomic, copy, readonly) NSArray<NSNumber *> *qualities;
/// One of `qualities`, or 0 for automatic.
@property (nonatomic) NSInteger quality;
@property (nonatomic) float speed;
@property (nonatomic, readonly) double position;
/// Not a number for live video, or before the video is ready.
@property (nonatomic, readonly) double duration;
@property (nonatomic, readonly, getter=isPlaying) BOOL playing;
/// Loading, or out of data while playing.
@property (nonatomic, readonly, getter=isWaiting) BOOL waiting;
@property (nonatomic, copy, readonly) NSArray<YTCaptionTrack *> *captionTracks;
/// Nil for no subtitles.
@property (nonatomic, strong) YTCaptionTrack *captionTrack;

- (void)start;
/// At the end of the video, playing starts it again. After a failure it tries again.
- (void)togglePlaying;
- (void)seekTo:(double)position;
/// Has to be called before the last reference is dropped.
- (void)stop;

@end
