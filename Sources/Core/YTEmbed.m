#import "YTEmbed.h"

NSURL *YTEmbedOrigin(NSString *bundleID) {
    return [NSURL URLWithString:[@"https://" stringByAppendingString:[bundleID lowercaseString]]];
}

/// Plain old JavaScript, for iOS 9.
static NSString *const Script =
    @"var player;"
    @"function send(message){webkit.messageHandlers.player.postMessage(message);}"
    @"function report(){if(!player||!player.getCurrentTime)return;"
    @"var data=player.getVideoData?player.getVideoData():{};"
    @"send({event:'state',time:player.getCurrentTime()||0,duration:player.getDuration()||0,state:player.getPlayerState(),"
    @"title:data.title||'',channel:data.author||'',"
    @"quality:player.getPlaybackQuality?player.getPlaybackQuality():''});}"
    @"function onYouTubeIframeAPIReady(){player=new YT.Player('player',{events:{"
    @"onReady:function(){send({event:'ready'});player.playVideo();setInterval(report,500);},"
    @"onStateChange:report,"
    @"onError:function(e){send({event:'error',code:e.data});}}});}"
    @"function play(){player.playVideo();}"
    @"function pause(){player.pauseVideo();}"
    @"function seek(seconds){player.seekTo(seconds,true);report();}"
    @"function speed(rate){player.setPlaybackRate(rate);}";

NSString *YTEmbedPage(NSString *videoID, double start, BOOL ownControls, BOOL subtitles, NSURL *origin) {
    NSCharacterSet *letters = [NSCharacterSet
        characterSetWithCharactersInString:@"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"];
    if ([videoID length] != 11 || [[videoID stringByTrimmingCharactersInSet:letters] length]) return nil;

    NSString *source = [NSString stringWithFormat:
        @"https://www.youtube.com/embed/%@?enablejsapi=1&amp;playsinline=1&amp;autoplay=1&amp;rel=0&amp;fs=0&amp;start=%ld%@%@&amp;origin=%@",
        videoID, (long)start, ownControls ? @"&amp;controls=0" : @"",
        subtitles ? @"&amp;cc_load_policy=1" : @"", [origin absoluteString]];
    return [NSString stringWithFormat:
        @"<!DOCTYPE html><html><head><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">"
        @"<style>html,body{margin:0;height:100%%;background:#000;overflow:hidden}iframe{border:0;width:100%%;height:100%%}</style></head>"
        @"<body><iframe id=\"player\" src=\"%@\" referrerpolicy=\"strict-origin-when-cross-origin\" "
        @"allow=\"autoplay; fullscreen\" allowfullscreen></iframe>"
        @"<script>%@</script><script src=\"https://www.youtube.com/iframe_api\"></script></body></html>", source, Script];
}

NSString *YTEmbedProblem(NSInteger code) {
    switch (code) {
        case 100: return @"The video is gone, or private.";
        case 101:
        case 150: return @"Its owner allows it only on YouTube itself. Hold it in a list to open it in Safari.";
        default: return [NSString stringWithFormat:@"YouTube's player reports error %ld.", (long)code];
    }
}

NSString *YTEmbedQualityText(NSString *quality) {
    NSDictionary *lines = @{ @"tiny" : @"144", @"small" : @"240", @"medium" : @"360", @"large" : @"480", @"hd720" : @"720", @"hd1080" : @"1080" };
    NSString *known = quality ? [lines objectForKey:quality] : nil;
    return known ? [NSString stringWithFormat:@"Auto (%@p)", known] : @"Auto";
}
