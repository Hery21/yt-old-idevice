#import "YTTheme.h"

// All of the app's pixel art, drawn into plain memory, so that it can be tested and looked at on Linux.

/// `width` x `height` pixels of 4 bytes: red, green, blue, alpha. Drawing outside it is ignored.
typedef struct {
    int width, height;
    uint8_t *pixels;
} YTCanvas;

/// A transparent canvas. YTCanvasFree has to follow.
YTCanvas YTCanvasMake(int width, int height);
void YTCanvasFree(YTCanvas canvas);

void YTFill(YTCanvas canvas, int x, int y, int width, int height, YTColor color);
/// A rectangle whose corners are cut in two steps.
void YTFillStepped(YTCanvas canvas, int x, int y, int width, int height, YTColor color);

typedef enum {
    YTIconBack, YTIconSearch, YTIconSetup, YTIconKept, YTIconClose, YTIconPlay, YTIconPause, YTIconBackward,
    YTIconForward,
    YTIconExpand, YTIconShrink, YTIconMinimise, YTIconCount
} YTIcon;

int YTIconWidth(YTIcon icon);
int YTIconHeight(YTIcon icon);
void YTDrawIcon(YTCanvas canvas, YTIcon icon, int x, int y, YTColor color);

/// Fills the canvas with a key: a face with a hard edge of 2 pixels below, which goes when it is pressed.
void YTDrawKey(YTCanvas canvas, YTTheme theme, YTColor face, BOOL pressed);
/// Fills the canvas with a window: an outline, a title bar of `barHeight`, and the background.
void YTDrawPanel(YTCanvas canvas, YTTheme theme, int barHeight);
/// Fills the canvas with a switch.
void YTDrawSwitch(YTCanvas canvas, YTTheme theme, BOOL on);

typedef enum { YTPoseIdle, YTPoseLooking, YTPoseAsleep, YTPoseFailed } YTPose;

enum { YTRabbitWidth = 72, YTRabbitHeight = 60 };
/// The rabbit sits on the line `ground`, with its left side at `x`. Its body is 48 wide; a sleeping one needs more.
void YTDrawRabbit(YTCanvas canvas, YTTheme theme, int x, int ground, YTPose pose);

/// Fills the canvas with the rooftop: sky, clouds, far roofs and the rabbit.
void YTDrawRooftop(YTCanvas canvas, YTTheme theme, YTPose pose);
/// A low bar with the rabbit looking over its lower edge at `x`.
void YTDrawHeader(YTCanvas canvas, YTTheme theme, int x, YTPose pose);

/// The seek bar's handle, the rabbit's head, around the point `x`, `y`. It is 13 wide and reaches 11 up and 6 down.
void YTDrawHandle(YTCanvas canvas, YTTheme theme, int x, int y, BOOL asleep);
