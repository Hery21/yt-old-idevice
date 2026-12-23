#import "YTSettingsViewController.h"

#import "YTLibrary.h"
#import "YTSettings.h"

@interface YTSettingsViewController ()
@property (nonatomic, copy) NSArray<UITableViewCell *> *cells;
@property (nonatomic, strong) UITableViewCell *clearHistoryCell;
@end

@implementation YTSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.tableView.backgroundColor = YTBackgroundColor();
    self.tableView.separatorColor = YTPlaceholderColor();
    self.tableView.tableFooterView = [[UIView alloc] init];

    self.clearHistoryCell = [self cellWithTitle:@"Clear history" details:nil];
    self.clearHistoryCell.selectionStyle = UITableViewCellSelectionStyleDefault;
    NSString *version = [NSBundle mainBundle].infoDictionary[@"CFBundleShortVersionString"];
    self.cells = @[
        [self switchCellWithTitle:@"Dark theme" details:nil key:YTDarkThemeKey],
        [self switchCellWithTitle:@"Skip sponsors"
                          details:@"Asks sponsor.ajay.app which parts to skip, without telling it which video you watch"
                              key:YTSkipSponsorsKey],
        self.clearHistoryCell,
        [self cellWithTitle:[@"OldTube " stringByAppendingString:version] details:nil],
    ];
}

- (UITableViewCell *)cellWithTitle:(NSString *)title details:(NSString *)details {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.backgroundColor = YTBackgroundColor();
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.textLabel.text = title;
    cell.textLabel.textColor = YTTextColor();
    cell.detailTextLabel.text = details;
    cell.detailTextLabel.textColor = YTSecondaryTextColor();
    return cell;
}

- (UITableViewCell *)switchCellWithTitle:(NSString *)title details:(NSString *)details key:(NSString *)key {
    UITableViewCell *cell = [self cellWithTitle:title details:details];
    UISwitch *control = [[UISwitch alloc] init];
    control.on = YTSetting(key);
    control.accessibilityIdentifier = key;
    [control addTarget:self action:@selector(change:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = control;
    return cell;
}

- (void)change:(UISwitch *)control {
    NSString *key = control.accessibilityIdentifier;
    [[NSUserDefaults standardUserDefaults] setBool:control.on forKey:key];
    if ([key isEqualToString:YTDarkThemeKey]) {
        [[NSNotificationCenter defaultCenter] postNotificationName:YTThemeDidChangeNotification object:nil];
    }
}

- (void)confirmClearingHistory {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Clear history?"
                                                                   message:@"This also forgets where you stopped in each video."
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Clear"
                                              style:UIAlertActionStyleDestructive
                                            handler:^(UIAlertAction *action) { [YTSharedLibrary() clearHistory]; }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.cells.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return self.cells[(NSUInteger)indexPath.row];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (self.cells[(NSUInteger)indexPath.row] == self.clearHistoryCell) [self confirmClearingHistory];
}

@end
