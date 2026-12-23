#import <UIKit/UIKit.h>

/// The place of the player, and the rabbit with a line while there is no player to see.
@interface YTPictureView : UIView
@property (nonatomic, strong) UIView *playerView;
/// With neither, the player is shown.
- (void)showLoading:(BOOL)loading failure:(NSString *)failure;
@end
