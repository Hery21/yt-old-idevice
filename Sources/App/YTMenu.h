#import <UIKit/UIKit.h>

/// Shows a menu of `titles` at a UIBarButtonItem or a UIView. `selected` gets a check mark, unless it is NSNotFound.
void YTShowMenu(UIViewController *controller, id source, NSArray<NSString *> *titles, NSUInteger selected,
                void (^choose)(NSUInteger index));
