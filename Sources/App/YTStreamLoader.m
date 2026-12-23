#import "YTStreamLoader.h"

#import "YTInnerTube.h"
#import "YTMasterPlaylist.h"

// A scheme AVFoundation cannot load by itself, so it asks this class for the playlist.
static NSString *const PlaylistURL = @"ytplaylist://localhost/master.m3u8";

// Undocumented, but the only way to give AVPlayer's own requests a user agent.
static NSString *const AssetHeadersKey = @"AVURLAssetHTTPHeaderFieldsKey";

@interface YTStreamLoader ()
@property (nonatomic, copy) NSData *playlist;
@end

/// The playlist's quality lines, without any URLs.
static NSString *Variants(NSString *playlist) {
    NSPredicate *isVariant = [NSPredicate predicateWithFormat:@"SELF BEGINSWITH '#EXT-X-STREAM-INF:'"];
    NSArray *lines = [playlist componentsSeparatedByString:@"\n"];
    return [[lines filteredArrayUsingPredicate:isVariant] componentsJoinedByString:@"\n"];
}

@implementation YTStreamLoader

- (void)loadVideo:(NSString *)videoID
        maxHeight:(NSInteger)maxHeight
       completion:(void (^)(AVURLAsset *, NSError *))completion {
    [self send:YTVisitorRequest() completion:^(NSData *visitorReply, NSError *error) {
        NSString *visitorData = visitorReply ? YTVisitorDataFromReply(visitorReply, &error) : nil;
        if (!visitorData) return completion(nil, error);

        [self send:YTPlayerRequest(videoID, visitorData) completion:^(NSData *playerReply, NSError *error) {
            NSURL *playlistURL = playerReply ? YTPlaylistURLFromPlayerReply(playerReply, &error) : nil;
            if (!playlistURL) return completion(nil, error);

            NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:playlistURL];
            [request setValue:YTUserAgent forHTTPHeaderField:@"User-Agent"];
            [self send:request completion:^(NSData *playlist, NSError *error) {
                AVURLAsset *asset = playlist ? [self assetWithPlaylist:playlist maxHeight:maxHeight error:&error] : nil;
                completion(asset, error);
            }];
        }];
    }];
}

- (AVURLAsset *)assetWithPlaylist:(NSData *)data maxHeight:(NSInteger)maxHeight error:(NSError **)error {
    NSString *original = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    NSString *filtered = YTFilteredMasterPlaylist(original, maxHeight);
    self.log([NSString stringWithFormat:@"YouTube offers:\n%@", Variants(original)]);
    if (!filtered) {
        *error = [NSError errorWithDomain:YTInnerTubeErrorDomain
                                     code:2
                                 userInfo:@{ NSLocalizedDescriptionKey : @"The playlist has nothing this iPad can play" }];
        return nil;
    }
    self.log([NSString stringWithFormat:@"Playable here:\n%@", Variants(filtered)]);
    self.playlist = [filtered dataUsingEncoding:NSUTF8StringEncoding];

    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:[NSURL URLWithString:PlaylistURL]
                                            options:@{ AssetHeadersKey : @{ @"User-Agent" : YTUserAgent } }];
    [asset.resourceLoader setDelegate:self queue:dispatch_get_main_queue()];
    return asset;
}

- (void)send:(NSURLRequest *)request completion:(void (^)(NSData *data, NSError *error))completion {
    void (^finish)(NSData *, NSURLResponse *, NSError *) = ^(NSData *data, NSURLResponse *response, NSError *error) {
        NSInteger status = [(NSHTTPURLResponse *)response statusCode];
        self.log([NSString stringWithFormat:@"%@: HTTP %ld, %lu bytes", request.URL.host, (long)status,
                                            (unsigned long)data.length]);
        if (!error && status != 200) {
            error = [NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorBadServerResponse userInfo:nil];
        }
        completion(error ? nil : data, error);
    };
    [[[NSURLSession sharedSession] dataTaskWithRequest:request
                                     completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                                         dispatch_async(dispatch_get_main_queue(), ^{ finish(data, response, error); });
                                     }] resume];
}

#pragma mark - AVAssetResourceLoaderDelegate

- (BOOL)resourceLoader:(AVAssetResourceLoader *)resourceLoader
    shouldWaitForLoadingOfRequestedResource:(AVAssetResourceLoadingRequest *)loadingRequest {
    loadingRequest.response = [[NSURLResponse alloc] initWithURL:loadingRequest.request.URL
                                                        MIMEType:@"application/vnd.apple.mpegurl"
                                           expectedContentLength:(NSInteger)self.playlist.length
                                                textEncodingName:@"UTF-8"];
    [loadingRequest.dataRequest respondWithData:self.playlist];
    [loadingRequest finishLoading];
    return YES;
}

@end
