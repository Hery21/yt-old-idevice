#import <UIKit/UIKit.h>

@class YTCaptionTrack, YTPlayback, YTVideo;

@protocol YTPlaybackDelegate <NSObject>
/// The video's title or channel has become known.
- (void)playbackDidLoad:(YTPlayback *)playback;
/// The position or the state has changed. Often called.
- (void)playbackDidChange:(YTPlayback *)playback;
- (void)playback:(YTPlayback *)playback log:(NSString *)line;
@end

/// Plays one video, from where it was left. It keeps the position in the history, and skips sponsors if the user
/// wants that. Use a subclass: YTStreamPlayback is our own player, YTEmbedPlayback is YouTube's.
@interface YTPlayback : NSObject

- (instancetype)initWithVideo:(YTVideo *)video delegate:(id<YTPlaybackDelegate>)delegate;

/// The picture.
@property (nonatomic, strong, readonly) UIView *view;
/// Details that were missing are filled in when the video has loaded.
@property (nonatomic, strong, readonly) YTVideo *video;

/// NO if the player does not answer to our controls. Its own still work.
@property (nonatomic, readonly) BOOL usesOurControls;
@property (nonatomic) float speed;
@property (nonatomic, readonly) double position;
/// 0 for live video, or before it is known.
@property (nonatomic, readonly) double duration;
@property (nonatomic, readonly, getter=isPlaying) BOOL playing;
/// There is no picture to see yet.
@property (nonatomic, readonly, getter=isLoading) BOOL loading;
/// Why the video does not play, or nil.
@property (nonatomic, copy, readonly) NSString *failure;

/// The quality of the present picture, such as "720p". Nil if it is not known.
@property (nonatomic, copy, readonly) NSString *qualityText;
/// Those to choose from, best first, such as 1080. Empty if this player offers no choice.
@property (nonatomic, copy, readonly) NSArray<NSNumber *> *qualities;
/// One of `qualities`, or 0 for automatic.
@property (nonatomic) NSInteger quality;
/// Empty if there are no subtitles, or this player offers no choice.
@property (nonatomic, copy, readonly) NSArray<YTCaptionTrack *> *captionTracks;
/// Nil for no subtitles.
@property (nonatomic, strong) YTCaptionTrack *captionTrack;

/// Subclasses extend it.
- (void)start;
/// Has to be called before the last reference is dropped. Subclasses extend it.
- (void)stop;
/// At the end of the video, playing starts it again. After a failure it tries again.
- (void)togglePlaying;
- (void)seekTo:(double)position;

@end
