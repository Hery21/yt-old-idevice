#import "YTKey.h"

#import "YTLabel.h"
#import "YTSettings.h"

/// No icon.
static const YTIcon NoIcon = YTIconCount;

@interface YTKey ()
@property (nonatomic, strong) YTLabel *label;
@end

@implementation YTKey

+ (instancetype)keyWithTitle:(NSString *)title target:(id)target action:(SEL)action {
    YTKey *key = [[self alloc] init];
    key.title = title;
    [key addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return key;
}

+ (instancetype)keyWithIcon:(YTIcon)icon name:(NSString *)name target:(id)target action:(SEL)action {
    YTKey *key = [self keyWithTitle:nil target:target action:action];
    key.icon = icon;
    key.accessibilityLabel = name;
    return key;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    _icon = NoIcon;
    _theme = YTCurrentTheme();
    _label = [YTLabel labelWithFont:YTTitleFont() color:_theme.text];
    _label.textAlignment = NSTextAlignmentCenter;
    [self addSubview:_label];
    self.isAccessibilityElement = YES;
    self.accessibilityTraits = UIAccessibilityTraitButton;
    __weak typeof(self) weakSelf = self;
    self.draw = ^(YTCanvas canvas) { [weakSelf drawOn:canvas]; };
    return self;
}

- (void)drawOn:(YTCanvas)canvas {
    YTTheme theme = self.theme;
    YTDrawKey(canvas, theme, self.prominent ? theme.accent : theme.key, self.highlighted);
    self.label.textColor = YTUIColor(self.prominent ? theme.onAccent : theme.text);
    if (self.icon == NoIcon) return;
    // The face is 2 lower when pressed, and 2 less high than the key.
    YTDrawIcon(canvas, self.icon, (canvas.width - YTIconWidth(self.icon)) / 2,
               (canvas.height - 2 - YTIconHeight(self.icon)) / 2 + (self.highlighted ? 2 : 0),
               self.prominent ? theme.onAccent : theme.text);
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat down = self.highlighted ? YTPoints(2) : 0;
    self.label.frame = CGRectMake(0, down, self.bounds.size.width, self.bounds.size.height - YTPoints(2));
}

- (void)refresh {
    [self redraw];
    [self setNeedsLayout];
}

- (void)setHighlighted:(BOOL)highlighted {
    [super setHighlighted:highlighted];
    [self refresh];
}

- (void)setTitle:(NSString *)title {
    _title = [title copy];
    self.label.text = title;
    self.accessibilityLabel = title;
}

- (void)setIcon:(YTIcon)icon {
    if (icon == _icon) return;
    _icon = icon;
    [self refresh];
}

- (void)setProminent:(BOOL)prominent {
    if (prominent == _prominent) return;
    _prominent = prominent;
    [self refresh];
}

- (void)setTheme:(YTTheme)theme {
    _theme = theme;
    [self refresh];
}

@end
