#import "YTPlayback.h"

/// What only the kinds of playback need.
@interface YTPlayback ()
@property (nonatomic, weak, readonly) id<YTPlaybackDelegate> delegate;
@property (nonatomic, readwrite) double position;
@property (nonatomic, readwrite) double duration;
@property (nonatomic, copy, readwrite) NSString *failure;
@property (nonatomic, copy, readwrite) NSString *qualityText;
@property (nonatomic) BOOL stopped;

- (void)log:(NSString *)line;
/// To be called about twice a second while the video plays. Skips sponsors, and records the position now and then.
- (void)playsAt:(double)position;
/// Puts the present position in the history.
- (void)record;
@end
