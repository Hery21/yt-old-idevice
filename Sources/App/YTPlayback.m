#import "YTPlayback.h"

#import <CommonCrypto/CommonDigest.h>
#import <MediaPlayer/MediaPlayer.h>

#import "YTCues.h"
#import "YTLibrary.h"
#import "YTNetwork.h"
#import "YTPlayerInfo.h"
#import "YTSettings.h"
#import "YTSponsorBlock.h"
#import "YTStreamLoader.h"
#import "YTVideo.h"

/// How often a video may get new streams before it counts as failed.
static const NSUInteger MaxReloads = 2;
/// After playing this long, in seconds, the streams count as working again.
static const double ProvenAfter = 60;

/// An error without its user info, which can hold stream URLs and with them the user's IP address.
static NSString *Describe(NSError *error) {
    NSError *cause = error.userInfo[NSUnderlyingErrorKey];
    NSString *line = [NSString stringWithFormat:@"%@ (%@ %ld)", error.localizedDescription, error.domain, (long)error.code];
    return cause ? [line stringByAppendingFormat:@", caused by %@", Describe(cause)] : line;
}

static NSString *HashPrefix(NSString *videoID) {
    NSData *data = [videoID dataUsingEncoding:NSUTF8StringEncoding];
    unsigned char hash[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(data.bytes, (CC_LONG)data.length, hash);
    return [NSString stringWithFormat:@"%02x%02x", hash[0], hash[1]];
}

@interface YTPlayback ()
@property (nonatomic, weak) id<YTPlaybackDelegate> delegate;
@property (nonatomic, strong) YTStreamLoader *loader;
@property (nonatomic, copy, readwrite) NSArray<YTCaptionTrack *> *captionTracks;
@property (nonatomic, copy) NSArray *cues;
@property (nonatomic, copy) NSArray *skipSegments;
@property (nonatomic) BOOL skipping;
/// Where to go once the item is ready.
@property (nonatomic) double startPosition;
/// The last known position. A failed item no longer tells.
@property (nonatomic, readwrite) double position;
@property (nonatomic) double positionAtReload;
@property (nonatomic) NSUInteger reloads;
@property (nonatomic) NSUInteger ticks;
@property (nonatomic) BOOL failed;
@property (nonatomic, strong) id timeObserver;
@property (nonatomic, strong) MPMediaItemArtwork *artwork;
@property (nonatomic, copy) NSDictionary<NSString *, id> *remoteTargets;
@end

@implementation YTPlayback

- (instancetype)initWithVideo:(YTVideo *)video delegate:(id<YTPlaybackDelegate>)delegate {
    self = [super init];
    if (!self) return nil;
    _video = video;
    _delegate = delegate;
    _speed = 1;
    _player = [[AVPlayer alloc] init];
    return self;
}

- (void)start {
    [self observe];
    [self addRemoteCommands];
    [self loadArtwork];
    if (YTSetting(YTSkipSponsorsKey)) [self loadSkipSegments];
    [[AVAudioSession sharedInstance] setActive:YES error:NULL];
    [self log:[NSString stringWithFormat:@"iOS %@, video %@", [UIDevice currentDevice].systemVersion, self.video.videoID]];
    [self loadAtPosition:[YTSharedLibrary() positionInVideo:self.video.videoID]];
}

- (void)stop {
    self.loader = nil;
    [self.player pause];
    [self record];
    [self stopObserving];
    [self removeRemoteCommands];
    [MPNowPlayingInfoCenter defaultCenter].nowPlayingInfo = nil;
}

- (BOOL)isPlaying {
    return self.player.rate != 0;
}

- (BOOL)isWaiting {
    AVPlayerItem *item = self.player.currentItem;
    if (self.failed) return NO;
    if (item.status != AVPlayerItemStatusReadyToPlay) return YES;
    return self.skipping || (self.playing && item.playbackBufferEmpty);
}

- (double)duration {
    return CMTimeGetSeconds(self.player.currentItem.duration);
}

- (void)togglePlaying {
    if (self.failed) {
        self.failed = NO;
        self.reloads = 0;
        [self loadAtPosition:self.position];
        return [self.delegate playbackDidChange:self];
    }
    if (self.playing) return [self.player pause];
    if (self.position >= self.duration - 1) [self seekTo:0];
    self.player.rate = self.speed;
}

- (void)log:(NSString *)line {
    // With a prefix, so that `idevicesyslog -m 'OT '` finds every line.
    NSLog(@"OT %@", line);
    [self.delegate playback:self log:line];
}

#pragma mark - Streams

- (void)loadAtPosition:(double)position {
    self.position = self.startPosition = self.positionAtReload = position;
    YTStreamLoader *loader = [[YTStreamLoader alloc] init];
    __weak typeof(self) weakSelf = self;
    __weak YTStreamLoader *weakLoader = loader;
    loader.log = ^(NSString *line) { [weakSelf log:line]; };
    self.loader = loader;
    [loader loadVideo:self.video.videoID completion:^(YTPlayerInfo *info, NSError *error) {
        typeof(self) strongSelf = weakSelf;
        // A loader that is no longer ours was stopped or replaced.
        if (!strongSelf || !weakLoader || weakLoader != strongSelf.loader) return;
        if (!info) return [strongSelf fail:error];
        [strongSelf useInfo:info];
        [strongSelf.delegate playbackDidLoad:strongSelf];
        [strongSelf playItem];
    }];
}

- (void)useInfo:(YTPlayerInfo *)info {
    self.captionTracks = info.captions;
    self.video.title = self.video.title ?: info.title;
    self.video.channel = self.video.channel ?: info.channel;
    self.video.channelID = self.video.channelID ?: info.channelID;
}

- (void)playItem {
    AVPlayerItem *item = [AVPlayerItem playerItemWithAsset:[self.loader assetWithQuality:self.quality]];
    item.audioTimePitchAlgorithm = AVAudioTimePitchAlgorithmTimeDomain; // Speech keeps its pitch at other speeds.
    [self.player replaceCurrentItemWithPlayerItem:item];
}

/// Streams expire after some hours, and YouTube may refuse them earlier.
- (void)recoverFrom:(NSError *)error {
    [self log:[@"Playback stopped: " stringByAppendingString:Describe(error)]];
    [self.player replaceCurrentItemWithPlayerItem:nil]; // One failure can be reported in two ways: count it once.
    if (self.reloads >= MaxReloads) return [self fail:error];
    self.reloads++;
    [self log:@"Asking for new streams"];
    [self loadAtPosition:self.position];
}

- (void)fail:(NSError *)error {
    self.failed = YES;
    [self log:[@"FAILED: " stringByAppendingString:Describe(error)]];
    [self.delegate playback:self didFailWithError:error];
}

- (NSArray<NSNumber *> *)qualities {
    return self.loader.qualities;
}

- (void)setQuality:(NSInteger)quality {
    _quality = quality;
    if (!self.player.currentItem) return;
    self.startPosition = self.position;
    [self playItem];
}

- (void)setSpeed:(float)speed {
    _speed = speed;
    if (self.player.rate != 0) self.player.rate = speed;
}

#pragma mark - Observing

- (void)observe {
    [self.player addObserver:self forKeyPath:@"currentItem.status" options:0 context:NULL];
    [self.player addObserver:self forKeyPath:@"currentItem.presentationSize" options:0 context:NULL];
    [self.player addObserver:self forKeyPath:@"rate" options:0 context:NULL];
    __weak typeof(self) weakSelf = self;
    self.timeObserver = [self.player addPeriodicTimeObserverForInterval:CMTimeMake(1, 2)
                                                                  queue:dispatch_get_main_queue()
                                                             usingBlock:^(CMTime time) { [weakSelf tick]; }];
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self selector:@selector(itemDidEnd:) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
    [center addObserver:self selector:@selector(itemDidStop:) name:AVPlayerItemFailedToPlayToEndTimeNotification object:nil];
    [center addObserver:self selector:@selector(itemDidLogError:) name:AVPlayerItemNewErrorLogEntryNotification object:nil];
    [center addObserver:self selector:@selector(audioWasInterrupted:) name:AVAudioSessionInterruptionNotification object:nil];
}

- (void)stopObserving {
    if (!self.timeObserver) return;
    [self.player removeTimeObserver:self.timeObserver];
    self.timeObserver = nil;
    for (NSString *keyPath in @[ @"currentItem.status", @"currentItem.presentationSize", @"rate" ]) {
        [self.player removeObserver:self forKeyPath:keyPath];
    }
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
    // AVFoundation may report changes on a background thread.
    dispatch_async(dispatch_get_main_queue(), ^{
        AVPlayerItem *item = self.player.currentItem;
        if (!self.timeObserver || !item) return;
        if ([keyPath isEqualToString:@"rate"]) {
            [self rateDidChange];
        } else if ([keyPath hasSuffix:@"presentationSize"]) {
            [self log:[@"Picture size " stringByAppendingString:NSStringFromCGSize(item.presentationSize)]];
        } else if (item.status == AVPlayerItemStatusReadyToPlay) {
            [self itemIsReady];
        } else if (item.status == AVPlayerItemStatusFailed) {
            [self recoverFrom:item.error];
        }
    });
}

- (void)itemIsReady {
    [self log:@"Ready to play"];
    [self.delegate playbackDidLoad:self];
    double position = self.startPosition;
    self.startPosition = 0;
    if (position > 0) [self seekTo:position];
    self.player.rate = self.speed;
}

- (void)rateDidChange {
    // The lock screen's play button always starts at normal speed.
    if (self.player.rate == 1 && self.speed != 1) self.player.rate = self.speed;
    [self updateNowPlaying];
    [self.delegate playbackDidChange:self];
}

- (void)itemDidEnd:(NSNotification *)notification {
    if (notification.object != self.player.currentItem) return;
    [self record];
    [self.delegate playbackDidEnd:self];
}

- (void)itemDidStop:(NSNotification *)notification {
    if (notification.object != self.player.currentItem) return;
    [self recoverFrom:notification.userInfo[AVPlayerItemFailedToPlayToEndTimeErrorKey]];
}

- (void)itemDidLogError:(NSNotification *)notification {
    if (notification.object != self.player.currentItem) return;
    AVPlayerItemErrorLogEvent *event = self.player.currentItem.errorLog.events.lastObject;
    [self log:[NSString stringWithFormat:@"Stream error %ld (%@)", (long)event.errorStatusCode, event.errorDomain]];
}

- (void)audioWasInterrupted:(NSNotification *)notification {
    // iOS pauses by itself, for a call for example. Only going on is up to us.
    BOOL ended = [notification.userInfo[AVAudioSessionInterruptionTypeKey] unsignedIntegerValue] == AVAudioSessionInterruptionTypeEnded;
    NSUInteger options = [notification.userInfo[AVAudioSessionInterruptionOptionKey] unsignedIntegerValue];
    if (ended && (options & AVAudioSessionInterruptionOptionShouldResume)) [self.player play];
}

/// Twice a second while playing.
- (void)tick {
    AVPlayerItem *item = self.player.currentItem;
    // Before the jump to the start position, the item is still at 0.
    if (item.status != AVPlayerItemStatusReadyToPlay || self.startPosition > 0 || self.skipping) return;
    self.position = CMTimeGetSeconds(item.currentTime);
    if (self.position > self.positionAtReload + ProvenAfter) self.reloads = 0;
    [self.delegate playback:self showSubtitle:YTCueTextAt(self.cues, self.position)];
    [self.delegate playbackDidChange:self];

    double target = YTSkipTarget(self.skipSegments, self.position);
    if (target > 0 && self.player.rate != 0) {
        [self log:[NSString stringWithFormat:@"Skipping from %.0f to %.0f s", self.position, target]];
        [self seekTo:target];
    }
    self.ticks++;
    if (self.ticks % 20 == 0) [self logProgress];
    if (self.ticks % 30 == 0) [self record];
}

- (void)seekTo:(double)position {
    if (self.player.currentItem.status != AVPlayerItemStatusReadyToPlay) return;
    self.position = position;
    self.skipping = YES;
    [self.delegate playbackDidChange:self];
    __weak typeof(self) weakSelf = self;
    [self.player seekToTime:CMTimeMakeWithSeconds(position, 600)
              toleranceBefore:kCMTimeZero
               toleranceAfter:CMTimeMake(5, 1) // Lets it start at the next piece, which is quicker.
            completionHandler:^(BOOL finished) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    weakSelf.skipping = NO;
                    [weakSelf updateNowPlaying];
                    if (weakSelf) [weakSelf.delegate playbackDidChange:weakSelf];
                });
            }];
}

- (void)logProgress {
    AVPlayerItemAccessLogEvent *event = self.player.currentItem.accessLog.events.lastObject;
    [self log:[NSString stringWithFormat:@"%.0f s: %@, variant %.1f Mbps, network %.1f Mbps, dropped %ld frames, %ld stalls",
                                         self.position, NSStringFromCGSize(self.player.currentItem.presentationSize),
                                         event.indicatedBitrate / 1e6, event.observedBitrate / 1e6,
                                         (long)event.numberOfDroppedVideoFrames, (long)event.numberOfStalls]];
}

- (void)record {
    // A video that did not get to play keeps the position it had.
    if (self.position <= 0 || self.player.currentItem.status != AVPlayerItemStatusReadyToPlay) return;
    // A live video's duration is not a number, which the library understands.
    [YTSharedLibrary() recordVideo:self.video
                          position:self.position
                          duration:self.duration];
}

#pragma mark - Subtitles and sponsors

- (void)setCaptionTrack:(YTCaptionTrack *)captionTrack {
    _captionTrack = captionTrack;
    self.cues = nil;
    [self.delegate playback:self showSubtitle:nil];
    if (!captionTrack) return;
    __weak typeof(self) weakSelf = self;
    YTSend([NSURLRequest requestWithURL:captionTrack.URL], ^(NSData *data, NSError *error) {
        if (weakSelf.captionTrack != captionTrack) return;
        weakSelf.cues = data ? YTCuesFromData(data) : nil;
        [weakSelf log:[NSString stringWithFormat:@"Subtitles %@: %lu lines%@", captionTrack.name,
                                                 (unsigned long)weakSelf.cues.count, error ? [@", " stringByAppendingString:Describe(error)] : @""]];
    });
}

- (void)loadSkipSegments {
    __weak typeof(self) weakSelf = self;
    NSURL *url = YTSkipSegmentsURL(HashPrefix(self.video.videoID));
    YTSend([NSURLRequest requestWithURL:url], ^(NSData *data, NSError *error) {
        if (data) weakSelf.skipSegments = YTSkipSegmentsFromReply(data, weakSelf.video.videoID);
        // The service answers 404 if no video with this prefix has any.
        [weakSelf log:[NSString stringWithFormat:@"Parts to skip: %lu%@", (unsigned long)weakSelf.skipSegments.count,
                                                 error ? [@", " stringByAppendingString:Describe(error)] : @""]];
    });
}

#pragma mark - Lock screen

- (void)addRemoteCommands {
    MPRemoteCommandCenter *center = [MPRemoteCommandCenter sharedCommandCenter];
    center.skipForwardCommand.preferredIntervals = @[ @15 ];
    center.skipBackwardCommand.preferredIntervals = @[ @15 ];
    __weak typeof(self) weakSelf = self;
    id (^add)(MPRemoteCommand *, void (^)(void)) = ^(MPRemoteCommand *command, void (^action)(void)) {
        return [command addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent *event) {
            action();
            return MPRemoteCommandHandlerStatusSuccess;
        }];
    };
    self.remoteTargets = @{
        @"playCommand" : add(center.playCommand, ^{ [weakSelf.player play]; }),
        @"pauseCommand" : add(center.pauseCommand, ^{ [weakSelf.player pause]; }),
        @"togglePlayPauseCommand" : add(center.togglePlayPauseCommand, ^{
            if (weakSelf.player.rate == 0) {
                [weakSelf.player play];
            } else {
                [weakSelf.player pause];
            }
        }),
        @"skipForwardCommand" : add(center.skipForwardCommand, ^{ [weakSelf seekTo:weakSelf.position + 15]; }),
        @"skipBackwardCommand" : add(center.skipBackwardCommand, ^{ [weakSelf seekTo:MAX(0, weakSelf.position - 15)]; }),
    };
}

- (void)removeRemoteCommands {
    MPRemoteCommandCenter *center = [MPRemoteCommandCenter sharedCommandCenter];
    [self.remoteTargets enumerateKeysAndObjectsUsingBlock:^(NSString *command, id target, BOOL *stop) {
        [[center valueForKey:command] removeTarget:target];
    }];
    self.remoteTargets = nil;
}

- (void)loadArtwork {
    __weak typeof(self) weakSelf = self;
    YTSend([NSURLRequest requestWithURL:[self.video thumbnailURL]], ^(NSData *data, NSError *error) {
        UIImage *image = data ? [UIImage imageWithData:data] : nil;
        if (image) weakSelf.artwork = [[MPMediaItemArtwork alloc] initWithImage:image];
        if (weakSelf.timeObserver) [weakSelf updateNowPlaying];
    });
}

- (void)updateNowPlaying {
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    [info setValue:self.video.title forKey:MPMediaItemPropertyTitle];
    [info setValue:self.video.channel forKey:MPMediaItemPropertyArtist];
    [info setValue:self.artwork forKey:MPMediaItemPropertyArtwork];
    info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = @(self.position);
    info[MPNowPlayingInfoPropertyPlaybackRate] = @(self.player.rate);
    double duration = self.duration;
    if (isfinite(duration)) info[MPMediaItemPropertyPlaybackDuration] = @(duration);
    [MPNowPlayingInfoCenter defaultCenter].nowPlayingInfo = info;
}

@end
