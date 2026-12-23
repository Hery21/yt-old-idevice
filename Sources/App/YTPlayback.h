#import <UIKit/UIKit.h>

@class YTPlayback, YTVideo;

@protocol YTPlaybackDelegate <NSObject>
/// The video's title or channel has become known.
- (void)playbackDidLoad:(YTPlayback *)playback;
/// The position or the state has changed. Often called.
- (void)playbackDidChange:(YTPlayback *)playback;
- (void)playback:(YTPlayback *)playback log:(NSString *)line;
@end

/// Plays one video in YouTube's embedded player, from where it was left. It keeps the position in the history,
/// and skips sponsors if the user wants that.
@interface YTPlayback : NSObject

- (instancetype)initWithVideo:(YTVideo *)video delegate:(id<YTPlaybackDelegate>)delegate;

/// The player. YouTube does not allow anything to cover it while it plays.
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
/// The present one, such as "720p". It is chosen in the player's own menu.
@property (nonatomic, copy, readonly) NSString *qualityText;
/// There is no player to see yet.
@property (nonatomic, readonly, getter=isLoading) BOOL loading;
/// Why the video does not play, or nil.
@property (nonatomic, copy, readonly) NSString *failure;

- (void)start;
/// At the end of the video, playing starts it again. After a failure it tries again.
- (void)togglePlaying;
- (void)seekTo:(double)position;
- (void)stop;

@end
