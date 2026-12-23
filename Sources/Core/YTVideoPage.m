#import "YTVideoPage.h"

#import "YTJSON.h"
#import "YTVideo.h"

@implementation YTPlaylist
@synthesize playlistID = _playlistID;
@synthesize title = _title;
@synthesize thumbnailURL = _thumbnailURL;
@end

@implementation YTVideoPage

@synthesize videos = _videos;
@synthesize playlists = _playlists;
@synthesize continuation = _continuation;

@end

/// The first of several texts that is there.
static NSString *FirstText(id json, NSArray *paths) {
    for (NSString *path in paths) {
        NSString *text = YTTextAt(json, path);
        if (text) return text;
    }
    return nil;
}

static NSString *JoinedDetails(NSArray *details) {
    return [details count] ? [details componentsJoinedByString:@" · "] : nil;
}

static YTVideo *VideoFromRenderer(id renderer) {
    NSString *videoID = YTValueAt(renderer, @"videoId", [NSString class]);
    if (!videoID) return nil;

    NSMutableArray *details = [NSMutableArray array];
    NSString *views = FirstText(renderer, @[ @"shortViewCountText", @"viewCountText" ]);
    NSString *age = YTTextAt(renderer, @"publishedTimeText");
    if (views) [details addObject:views];
    if (age) [details addObject:age];
    NSArray *channelRuns = YTValueAt(renderer, @"shortBylineText.runs", [NSArray class]);

    YTVideo *video = [[YTVideo alloc] init];
    video.videoID = videoID;
    video.title = FirstText(renderer, @[ @"headline", @"title" ]);
    video.channel = YTTextAt(renderer, @"shortBylineText");
    video.channelID = YTValueAt([channelRuns firstObject], @"navigationEndpoint.browseEndpoint.browseId", [NSString class]);
    video.length = YTTextAt(renderer, @"lengthText");
    video.details = JoinedDetails(details);
    return video;
}

static NSString *LengthFromLockup(id lockup) {
    for (id overlay in YTValueAt(lockup, @"contentImage.thumbnailViewModel.overlays", [NSArray class])) {
        NSArray *badges = YTValueAt(overlay, @"thumbnailBottomOverlayViewModel.badges", [NSArray class])
                              ?: YTValueAt(overlay, @"thumbnailOverlayBadgeViewModel.thumbnailBadges", [NSArray class]);
        NSString *text = YTValueAt([badges firstObject], @"thumbnailBadgeViewModel.text", [NSString class]);
        if (text) return text;
    }
    return nil;
}

/// "Lockups" are YouTube's newer list items. Their channel is the part that links to one.
static YTVideo *VideoFromLockup(id lockup) {
    YTVideo *video = [[YTVideo alloc] init];
    video.videoID = YTValueAt(lockup, @"contentId", [NSString class]);
    video.title = YTValueAt(lockup, @"metadata.lockupMetadataViewModel.title.content", [NSString class]);
    video.length = LengthFromLockup(lockup);

    NSMutableArray *details = [NSMutableArray array];
    NSString *rows = @"metadata.lockupMetadataViewModel.metadata.contentMetadataViewModel.metadataRows";
    for (id row in YTValueAt(lockup, rows, [NSArray class])) {
        for (id part in YTValueAt(row, @"metadataParts", [NSArray class])) {
            NSString *text = YTValueAt(part, @"text.content", [NSString class]);
            id command = [YTValueAt(part, @"text.commandRuns", [NSArray class]) firstObject];
            NSString *channelID = YTValueAt(command, @"onTap.innertubeCommand.browseEndpoint.browseId", [NSString class]);
            if (channelID && !video.channelID) {
                video.channel = text;
                video.channelID = channelID;
            } else if (text) {
                [details addObject:text];
            }
        }
    }
    video.details = JoinedDetails(details);
    return video.videoID ? video : nil;
}

static YTPlaylist *Playlist(NSString *playlistID, NSString *title, NSArray *pictures) {
    if (!playlistID) return nil;
    NSString *url = YTValueAt([pictures firstObject], @"url", [NSString class]);
    YTPlaylist *playlist = [[YTPlaylist alloc] init];
    playlist.playlistID = playlistID;
    playlist.title = title;
    playlist.thumbnailURL = url ? [NSURL URLWithString:url] : nil;
    return playlist;
}

static YTPlaylist *PlaylistFromLockup(id lockup) {
    return Playlist(YTValueAt(lockup, @"contentId", [NSString class]),
                    YTValueAt(lockup, @"metadata.lockupMetadataViewModel.title.content", [NSString class]),
                    YTValueAt(lockup, @"contentImage.collectionThumbnailViewModel.primaryThumbnail.thumbnailViewModel.image.sources",
                              [NSArray class]));
}

static YTPlaylist *PlaylistFromRenderer(id renderer) {
    return Playlist(YTValueAt(renderer, @"playlistId", [NSString class]), YTTextAt(renderer, @"title"),
                    YTValueAt(renderer, @"thumbnail.thumbnails", [NSArray class]));
}

/// Searches the whole reply, because YouTube moves its lists around but keeps their items.
static void Collect(id json, NSMutableArray *videos, NSMutableArray *playlists, YTVideoPage *page) {
    if ([json isKindOfClass:[NSArray class]]) {
        for (id item in json) Collect(item, videos, playlists, page);
        return;
    }
    if (![json isKindOfClass:[NSDictionary class]]) return;

    for (NSString *key in @[ @"videoWithContextRenderer", @"videoRenderer", @"compactVideoRenderer",
                             @"playlistVideoRenderer", @"gridVideoRenderer" ]) {
        YTVideo *video = VideoFromRenderer([json objectForKey:key]);
        if (video) [videos addObject:video];
    }
    for (NSString *key in @[ @"compactPlaylistRenderer", @"gridPlaylistRenderer" ]) {
        YTPlaylist *playlist = PlaylistFromRenderer([json objectForKey:key]);
        if (playlist) [playlists addObject:playlist];
    }
    id lockup = [json objectForKey:@"lockupViewModel"];
    NSString *type = YTValueAt(lockup, @"contentType", [NSString class]);
    if ([type isEqualToString:@"LOCKUP_CONTENT_TYPE_VIDEO"]) {
        YTVideo *video = VideoFromLockup(lockup);
        if (video) [videos addObject:video];
    } else if ([type isEqualToString:@"LOCKUP_CONTENT_TYPE_PLAYLIST"]) {
        YTPlaylist *playlist = PlaylistFromLockup(lockup);
        if (playlist) [playlists addObject:playlist];
    }
    NSString *token = YTValueAt(json, @"continuationItemRenderer.continuationEndpoint.continuationCommand.token", [NSString class]);
    if (token) page.continuation = token;

    for (id key in json) Collect([json objectForKey:key], videos, playlists, page);
}

YTVideoPage *YTVideoPageFromReply(NSData *reply, NSError **error) {
    NSDictionary *json = YTJSONObject(reply, error);
    if (!json) return nil;
    YTVideoPage *page = [[YTVideoPage alloc] init];
    NSMutableArray *videos = [NSMutableArray array];
    NSMutableArray *playlists = [NSMutableArray array];
    Collect(json, videos, playlists, page);
    page.videos = videos;
    page.playlists = playlists;
    return page;
}
