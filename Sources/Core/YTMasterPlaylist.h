#import <Foundation/Foundation.h>

/// The qualities in an HLS master playlist that an iPad 3 can play, best first, as numbers such as 1080.
/// It can play H.264 with AAC, up to 1080p at 30 fps or 720p at 60 fps.
NSArray *YTPlaylistQualities(NSString *playlist);

/// The playlist with only the variants an iPad 3 can play. Nil if there are none.
/// `quality` is one of YTPlaylistQualities, or 0 for all of them, so that AVPlayer chooses.
/// `audioTrackID` is the sound to keep if the video has several. It is ignored if nil or not there.
NSString *YTFilteredMasterPlaylist(NSString *playlist, NSInteger quality, NSString *audioTrackID);
