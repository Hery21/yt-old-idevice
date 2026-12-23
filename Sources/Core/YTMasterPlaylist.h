#import <Foundation/Foundation.h>

/// Removes the variants an iPad 3 cannot decode from an HLS master playlist:
/// anything but H.264 with AAC, taller than `maxHeight`, or above 30 fps past 720p.
/// Every other line is kept. Returns nil if no variant is left.
NSString *YTFilteredMasterPlaylist(NSString *playlist, NSInteger maxHeight);
