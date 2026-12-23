#import "YTDialog.h"

#import "YTKey.h"
#import "YTLabel.h"
#import "YTSettings.h"

static const int BarHeight = 26;
static const CGFloat MenuWidth = 208, OptionHeight = 24, OptionSpacing = 6;

@interface YTDialog ()
@property (nonatomic, strong) YTPixelView *panel;
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIView *content;
@property (nonatomic, strong) YTKey *closeKey;
@property (nonatomic, copy) void (^choose)(NSUInteger index);
@end

@implementation YTDialog

+ (instancetype)showInView:(UIView *)view title:(NSString *)title content:(UIView *)content {
    YTDialog *dialog = [[self alloc] initWithFrame:view.bounds];
    dialog.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    dialog.content = content;
    YTTheme theme = YTCurrentTheme();

    UIControl *outside = [[UIControl alloc] initWithFrame:dialog.bounds];
    outside.autoresizingMask = dialog.autoresizingMask;
    outside.backgroundColor = [YTUIColor(theme.line) colorWithAlphaComponent:0.55];
    [outside addTarget:dialog action:@selector(close) forControlEvents:UIControlEventTouchDown];
    [dialog addSubview:outside];

    dialog.panel = [[YTPixelView alloc] init];
    dialog.panel.draw = ^(YTCanvas canvas) { YTDrawPanel(canvas, theme, BarHeight); };
    [dialog addSubview:dialog.panel];

    YTLabel *titleLabel = [YTLabel labelWithFont:YTTitleFont() color:theme.text];
    titleLabel.text = title;
    titleLabel.frame = YTArtRect(14, 4, YTArtPixels(content.bounds.size.width) - 40, 22);
    [dialog.panel addSubview:titleLabel];
    dialog.closeKey = [YTKey keyWithIcon:YTIconClose name:@"Close" target:dialog action:@selector(close)];
    [dialog.panel addSubview:dialog.closeKey];

    // Only scrolls if the screen is too low for the content.
    dialog.scrollView = [[UIScrollView alloc] init];
    dialog.scrollView.contentSize = content.bounds.size;
    [dialog.scrollView addSubview:content];
    [dialog.panel addSubview:dialog.scrollView];
    [view addSubview:dialog];
    return dialog;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = YTArtPixels(self.content.bounds.size.width) + 4, top = BarHeight + 2;
    CGFloat height = MIN(YTArtPixels(self.content.bounds.size.height) + top + 4, YTArtPixels(self.bounds.size.height) - 24);
    self.panel.frame = YTArtRect(floor((YTArtPixels(self.bounds.size.width) - width) / 2),
                                 floor((YTArtPixels(self.bounds.size.height) - height) / 2), width, height);
    self.scrollView.frame = YTArtRect(2, top, width - 4, height - top - 4);
    self.closeKey.frame = YTArtRect(width - 32, 5, 26, 20);
}

- (void)close {
    [self removeFromSuperview];
}

+ (void)showInView:(UIView *)view
             title:(NSString *)title
           options:(NSArray<NSString *> *)options
          selected:(NSUInteger)selected
            choose:(void (^)(NSUInteger index))choose {
    UIView *content = [[UIView alloc] initWithFrame:YTArtRect(0, 0, MenuWidth, 12 + options.count * (OptionHeight + OptionSpacing) + 6)];
    YTDialog *dialog = [self showInView:view title:title content:content];
    dialog.choose = choose;
    [options enumerateObjectsUsingBlock:^(NSString *option, NSUInteger index, BOOL *stop) {
        YTKey *key = [YTKey keyWithTitle:option target:dialog action:@selector(didChoose:)];
        key.tag = (NSInteger)index;
        key.prominent = index == selected;
        key.frame = YTArtRect(12, 12 + index * (OptionHeight + OptionSpacing), MenuWidth - 24, OptionHeight);
        [content addSubview:key];
    }];
}

- (void)didChoose:(YTKey *)key {
    [self close];
    self.choose((NSUInteger)key.tag);
}

@end
