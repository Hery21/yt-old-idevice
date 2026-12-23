#import <Foundation/Foundation.h>

/// The address by which the app tells YouTube's embedded player who it is. YouTube asks for the app's ID here.
NSURL *YTEmbedOrigin(NSString *bundleID);

/// A page that contains only YouTube's own embedded player. It has to be loaded with YTEmbedOrigin as its address.
NSString *YTEmbedPage(NSString *videoID, double start);
