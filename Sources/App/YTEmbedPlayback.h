#import "YTPlayback.h"

/// YouTube's own embedded player, for videos whose streams YouTube does not give to our player. Its controls show when it
/// is tapped. YouTube does not allow anything to cover it, and it stops in the background.
@interface YTEmbedPlayback : YTPlayback
@end
