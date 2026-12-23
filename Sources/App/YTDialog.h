#import <UIKit/UIKit.h>

/// Our pop-up: a window over the darkened screen. The key in its corner or a tap outside closes it.
@interface YTDialog : UIView

/// `content` keeps its size.
+ (instancetype)showInView:(UIView *)view title:(NSString *)title content:(UIView *)content;

/// A choice of `options`. `selected` stands out, unless it is NSNotFound.
+ (void)showInView:(UIView *)view
             title:(NSString *)title
           options:(NSArray<NSString *> *)options
          selected:(NSUInteger)selected
            choose:(void (^)(NSUInteger index))choose;

- (void)close;

@end
