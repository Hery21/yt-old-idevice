#import "YTEmbed.h"

NSURL *YTEmbedOrigin(NSString *bundleID) {
    return [NSURL URLWithString:[@"https://" stringByAppendingString:[bundleID lowercaseString]]];
}

NSString *YTEmbedPage(NSString *videoID, double start) {
    return [NSString stringWithFormat:
        @"<!DOCTYPE html><html><head><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">"
        @"<style>html,body{margin:0;height:100%%;background:#000;overflow:hidden}iframe{border:0;width:100%%;height:100%%}</style></head>"
        @"<body><iframe src=\"https://www.youtube.com/embed/%@?playsinline=1&amp;autoplay=1&amp;start=%ld\" "
        @"referrerpolicy=\"strict-origin-when-cross-origin\" allow=\"autoplay; fullscreen\" allowfullscreen></iframe></body></html>",
        videoID, (long)start];
}
