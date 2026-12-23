#import <Foundation/Foundation.h>

/// One subtitle, shown from `start` to `end`, in seconds.
@interface YTCue : NSObject {
  @private
    double _start;
    double _end;
    NSString *_text;
}
@property (nonatomic) double start;
@property (nonatomic) double end;
@property (nonatomic, copy) NSString *text;
@end

/// Reads a subtitle file in YouTube's "json3" format. Nil if it is something else.
NSArray *YTCuesFromData(NSData *data);

/// What to show at `time`. Nil for nothing. Of overlapping cues, the one that began last.
NSString *YTCueTextAt(NSArray *cues, double time);
