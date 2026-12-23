#import "YTMenu.h"

void YTShowMenu(UIViewController *controller, id source, NSArray<NSString *> *titles, NSUInteger selected,
                void (^choose)(NSUInteger index)) {
    UIAlertController *menu = [UIAlertController alertControllerWithTitle:nil
                                                                  message:nil
                                                           preferredStyle:UIAlertControllerStyleActionSheet];
    [titles enumerateObjectsUsingBlock:^(NSString *title, NSUInteger index, BOOL *stop) {
        [menu addAction:[UIAlertAction actionWithTitle:index == selected ? [@"✓ " stringByAppendingString:title] : title
                                                 style:UIAlertActionStyleDefault
                                               handler:^(UIAlertAction *action) { choose(index); }]];
    }];
    // An iPad shows menus as popovers, which have to point at something.
    if ([source isKindOfClass:[UIBarButtonItem class]]) {
        menu.popoverPresentationController.barButtonItem = source;
    } else {
        menu.popoverPresentationController.sourceView = source;
        menu.popoverPresentationController.sourceRect = [source bounds];
    }
    [controller presentViewController:menu animated:YES completion:nil];
}
