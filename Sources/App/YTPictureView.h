#import <AVFoundation/AVFoundation.h>
#import <UIKit/UIKit.h>

/// The moving picture, subtitles on it, and the rabbit with a line while there is no picture.
@interface YTPictureView : UIView
/// Nil lets the sound go on without the picture.
@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic, copy) NSString *subtitle;
- (void)showWaiting:(BOOL)waiting;
- (void)showFailure:(NSString *)reason;
/// Art pixels at the bottom that are covered by the player's bar.
@property (nonatomic) CGFloat coveredHeight;
@end
