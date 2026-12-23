#import <UIKit/UIKit.h>

/// YouTube's own embedded player, for videos that YouTube does not give to ours. It has its own controls.
@interface YTEmbedView : UIView
@property (nonatomic, copy) void (^log)(NSString *line);
- (void)loadVideo:(NSString *)videoID at:(double)start;
@end
