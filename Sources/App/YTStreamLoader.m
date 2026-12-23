#import "YTStreamLoader.h"

#import "YTInnerTube.h"
#import "YTJSON.h"
#import "YTMasterPlaylist.h"
#import "YTNetwork.h"
#import "YTPlayerInfo.h"

// A scheme AVFoundation cannot load by itself, so it asks this class for the playlist.
static NSString *const PlaylistURLFormat = @"ytplaylist://localhost/%ld/master.m3u8";

// Undocumented, but the only way to give AVPlayer's own requests a user agent.
static NSString *const AssetHeadersKey = @"AVURLAssetHTTPHeaderFieldsKey";

@interface YTStreamLoader ()
@property (nonatomic, copy) NSString *originalPlaylist;
@property (nonatomic, copy) NSString *audioTrackID;
@property (nonatomic, copy) NSData *servedPlaylist;
@end

@implementation YTStreamLoader

- (void)loadVideo:(NSString *)videoID completion:(void (^)(YTPlayerInfo *, NSError *))completion {
    [self send:YTVisitorRequest() completion:^(NSData *visitorReply, NSError *error) {
        NSString *visitorData = visitorReply ? YTVisitorDataFromReply(visitorReply, &error) : nil;
        if (!visitorData) return completion(nil, error);

        [self send:YTPlayerRequest(videoID, visitorData) completion:^(NSData *playerReply, NSError *error) {
            YTPlayerInfo *info = playerReply ? YTPlayerInfoFromReply(playerReply, &error) : nil;
            if (!info) return completion(nil, error);

            NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:info.playlistURL];
            [request setValue:YTPlayerUserAgent() forHTTPHeaderField:@"User-Agent"];
            [self send:request completion:^(NSData *playlist, NSError *error) {
                if (!playlist) return completion(nil, error);
                self.originalPlaylist = [[NSString alloc] initWithData:playlist encoding:NSUTF8StringEncoding];
                self.audioTrackID = info.audioTrackID;
                [self logVariants];
                if (self.qualities.count) {
                    completion(info, nil);
                } else {
                    completion(nil, YTError(@"The playlist has nothing this iPad can play"));
                }
            }];
        }];
    }];
}

- (NSArray<NSNumber *> *)qualities {
    return YTPlaylistQualities(self.originalPlaylist);
}

- (AVURLAsset *)assetWithQuality:(NSInteger)quality {
    NSString *playlist = YTFilteredMasterPlaylist(self.originalPlaylist, quality, self.audioTrackID);
    self.servedPlaylist = [playlist dataUsingEncoding:NSUTF8StringEncoding];
    // Each quality has its own address, so that no playlist can be mistaken for another.
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:PlaylistURLFormat, (long)quality]];
    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url
                                            options:@{ AssetHeadersKey : @{ @"User-Agent" : YTPlayerUserAgent() } }];
    [asset.resourceLoader setDelegate:self queue:dispatch_get_main_queue()];
    return asset;
}

/// Logs what YouTube offers, without any URLs.
- (void)logVariants {
    for (NSString *line in [self.originalPlaylist componentsSeparatedByString:@"\n"]) {
        if ([line hasPrefix:@"#EXT-X-STREAM-INF:"]) self.log(line);
    }
    self.log([NSString stringWithFormat:@"Playable here: %@. Sound: %@", [self.qualities componentsJoinedByString:@", "],
                                        self.audioTrackID ?: @"only one"]);
}

- (void)send:(NSURLRequest *)request completion:(void (^)(NSData *data, NSError *error))completion {
    YTSend(request, ^(NSData *data, NSError *error) {
        if (data) self.log([NSString stringWithFormat:@"%@ sent %lu bytes", request.URL.host, (unsigned long)data.length]);
        completion(data, error);
    });
}

#pragma mark - AVAssetResourceLoaderDelegate

- (BOOL)resourceLoader:(AVAssetResourceLoader *)resourceLoader
    shouldWaitForLoadingOfRequestedResource:(AVAssetResourceLoadingRequest *)loadingRequest {
    loadingRequest.response = [[NSURLResponse alloc] initWithURL:loadingRequest.request.URL
                                                        MIMEType:@"application/vnd.apple.mpegurl"
                                           expectedContentLength:(NSInteger)self.servedPlaylist.length
                                                textEncodingName:@"UTF-8"];
    [loadingRequest.dataRequest respondWithData:self.servedPlaylist];
    [loadingRequest finishLoading];
    return YES;
}

@end
