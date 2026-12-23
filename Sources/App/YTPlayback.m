#import "YTPlaybackSubclass.h"

#import <CommonCrypto/CommonDigest.h>

#import "YTLibrary.h"
#import "YTNetwork.h"
#import "YTSettings.h"
#import "YTSponsorBlock.h"
#import "YTVideo.h"

static NSString *HashPrefix(NSString *videoID) {
    NSData *data = [videoID dataUsingEncoding:NSUTF8StringEncoding];
    unsigned char hash[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(data.bytes, (CC_LONG)data.length, hash);
    return [NSString stringWithFormat:@"%02x%02x", hash[0], hash[1]];
}

@interface YTPlayback ()
@property (nonatomic, copy) NSArray *skipSegments;
@property (nonatomic) NSUInteger reports;
@end

@implementation YTPlayback

- (instancetype)initWithVideo:(YTVideo *)video delegate:(id<YTPlaybackDelegate>)delegate {
    self = [super init];
    if (!self) return nil;
    _video = video;
    _delegate = delegate;
    _speed = 1;
    return self;
}

- (UIView *)view {
    return nil;
}

- (BOOL)usesOurControls {
    return YES;
}

- (BOOL)isPlaying {
    return NO;
}

- (BOOL)isLoading {
    return NO;
}

- (NSArray<NSNumber *> *)qualities {
    return @[];
}

- (NSArray<YTCaptionTrack *> *)captionTracks {
    return @[];
}

- (void)start {
    [self log:[NSString stringWithFormat:@"iOS %@, video %@", [UIDevice currentDevice].systemVersion, self.video.videoID]];
    if (YTSetting(YTSkipSponsorsKey)) [self loadSkipSegments];
    self.position = [YTSharedLibrary() positionInVideo:self.video.videoID];
}

- (void)stop {
    [self record];
    self.stopped = YES;
}

- (void)togglePlaying {
}

- (void)seekTo:(double)position {
}

- (void)log:(NSString *)line {
    // With a prefix, so that `idevicesyslog -m 'OT '` finds every line.
    NSLog(@"OT %@", line);
    [self.delegate playback:self log:line];
}

- (void)playsAt:(double)position {
    self.position = position;
    [self.delegate playbackDidChange:self];
    double target = YTSkipTarget(self.skipSegments, position);
    if (target > 0 && self.playing) {
        [self log:[NSString stringWithFormat:@"Skipping from %.0f to %.0f s", position, target]];
        [self seekTo:target];
    }
    if (++self.reports % 30 == 0) [self record];
}

- (void)record {
    // A video that did not get to play keeps the position it had. Its duration is not known.
    if (self.stopped || self.position <= 0 || self.duration <= 0) return;
    [YTSharedLibrary() recordVideo:self.video position:self.position duration:self.duration];
}

- (void)loadSkipSegments {
    __weak typeof(self) weakSelf = self;
    NSURL *url = YTSkipSegmentsURL(HashPrefix(self.video.videoID));
    YTSend([NSURLRequest requestWithURL:url], ^(NSData *data, NSError *error) {
        if (data) weakSelf.skipSegments = YTSkipSegmentsFromReply(data, weakSelf.video.videoID);
        // The service answers 404 if no video with this prefix has any.
        [weakSelf log:[NSString stringWithFormat:@"Parts to skip: %lu%@", (unsigned long)weakSelf.skipSegments.count,
                                                 error ? [@", " stringByAppendingString:error.localizedDescription] : @""]];
    });
}

@end
