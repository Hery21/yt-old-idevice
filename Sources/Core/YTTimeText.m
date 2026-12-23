#import "YTTimeText.h"

NSString *YTTimeText(double seconds) {
    long time = isfinite(seconds) && seconds > 0 ? (long)seconds : 0;
    if (time >= 3600) return [NSString stringWithFormat:@"%ld:%02ld:%02ld", time / 3600, time / 60 % 60, time % 60];
    return [NSString stringWithFormat:@"%ld:%02ld", time / 60, time % 60];
}
