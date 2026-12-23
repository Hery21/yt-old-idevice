#import <UIKit/UIKit.h>

/// What the Setup pop-up contains: themes, switches, account and history. It has its final size from the start.
@interface YTSetupView : UIView
@property (nonatomic, copy) void (^signIn)(void);
@property (nonatomic, copy) void (^historyWasCleared)(void);
@end
