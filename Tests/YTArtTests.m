#import "YTArt.h"
#import "YTTest.h"

static YTColor At(YTCanvas canvas, int x, int y) {
    uint8_t *pixel = canvas.pixels + 4 * (y * canvas.width + x);
    return (YTColor)(pixel[0] << 16 | pixel[1] << 8 | pixel[2]);
}

static BOOL IsClear(YTCanvas canvas, int x, int y) {
    return canvas.pixels[4 * (y * canvas.width + x) + 3] == 0;
}

static double Luminance(YTColor color) {
    double sum = 0, weights[] = { 0.2126, 0.7152, 0.0722 };
    for (int i = 0; i < 3; i++) {
        double part = (color >> (16 - 8 * i) & 0xFF) / 255.0;
        sum += weights[i] * (part <= 0.03928 ? part / 12.92 : pow((part + 0.055) / 1.055, 2.4));
    }
    return sum;
}

static double Contrast(YTColor a, YTColor b) {
    double first = Luminance(a) + 0.05, second = Luminance(b) + 0.05;
    return MAX(first, second) / MIN(first, second);
}

static void EveryThemeIsReadable(void) {
    for (int i = 0; i < YTThemeCount; i++) {
        YTTheme theme = YTThemeWithID(i);
        YTAssert(Contrast(theme.text, theme.background) >= 4.5);
        YTAssert(Contrast(theme.text, theme.bar) >= 4.5);
        YTAssert(Contrast(theme.text, theme.key) >= 4.5);
        YTAssert(Contrast(theme.quietText, theme.background) >= 4.5);
        YTAssert(Contrast(theme.onAccent, theme.accent) >= 4.5);
        // An accent has to be told from the parts around it, though not to be read.
        YTAssert(Contrast(theme.accent, theme.bar) >= 3);
    }
}

static void UnknownThemesGiveTheFirst(void) {
    YTAssert(YTThemeWithID(-1).background == YTThemeWithID(0).background);
    YTAssert(YTThemeWithID(99).background == YTThemeWithID(0).background);
    YTAssertEqual(YTThemeName(YTThemeDenim), @"Denim");
    YTAssertEqual(YTThemeName(99), @"Sky");
}

static void DrawingStaysInsideTheCanvas(void) {
    // Guard bytes around the pixels would be overwritten by drawing outside.
    uint8_t memory[4 * 4 * 4 + 2];
    memset(memory, 7, sizeof(memory));
    YTCanvas canvas = { 4, 4, memory + 1 };
    YTFill(canvas, -5, -5, 100, 100, 0x123456);
    YTFill(canvas, 3, 3, -2, 5, 0xFFFFFF);
    YTAssert(memory[0] == 7 && memory[sizeof(memory) - 1] == 7);
    YTAssert(At(canvas, 0, 0) == 0x123456 && At(canvas, 3, 3) == 0x123456);
    for (int pose = YTPoseIdle; pose <= YTPoseFailed; pose++) YTDrawRabbit(canvas, YTThemeWithID(0), -20, 20, pose);
    YTDrawRooftop(canvas, YTThemeWithID(0), YTPoseIdle);
    YTDrawHeader(canvas, YTThemeWithID(0), 0, YTPoseIdle);
    YTDrawKey(canvas, YTThemeWithID(0), 0, NO);
    YTDrawPanel(canvas, YTThemeWithID(0), 20);
    YTDrawSwitch(canvas, YTThemeWithID(0), YES);
    YTAssert(memory[0] == 7 && memory[sizeof(memory) - 1] == 7);
}

static void KeysGoDownWhenPressed(void) {
    YTTheme theme = YTThemeWithID(0);
    YTCanvas up = YTCanvasMake(20, 12), down = YTCanvasMake(20, 12);
    YTDrawKey(up, theme, theme.key, NO);
    YTDrawKey(down, theme, theme.key, YES);
    YTAssert(At(up, 10, 0) == theme.key && At(up, 10, 11) == theme.line);
    YTAssert(IsClear(down, 10, 0) && At(down, 10, 11) == theme.key);
    YTAssert(IsClear(up, 0, 0));
    YTCanvasFree(up);
    YTCanvasFree(down);
}

static void IconsAreWholeRectangles(void) {
    for (int icon = 0; icon < YTIconCount; icon++) {
        YTAssert(YTIconWidth(icon) >= 6 && YTIconHeight(icon) >= 7);
        YTCanvas canvas = YTCanvasMake(YTIconWidth(icon) + 1, YTIconHeight(icon));
        YTDrawIcon(canvas, icon, 0, 0, 0xFF0000);
        BOOL drawn = NO;
        for (int y = 0; y < canvas.height; y++) {
            YTAssert(IsClear(canvas, canvas.width - 1, y));
            for (int x = 0; x < canvas.width; x++) drawn |= !IsClear(canvas, x, y);
        }
        YTAssert(drawn);
        YTCanvasFree(canvas);
    }
}

static void PosesDiffer(void) {
    NSMutableSet *pictures = [NSMutableSet set];
    for (int pose = YTPoseIdle; pose <= YTPoseFailed; pose++) {
        YTCanvas canvas = YTCanvasMake(YTRabbitWidth, YTRabbitHeight);
        YTDrawRabbit(canvas, YTThemeWithID(0), 0, YTRabbitHeight, pose);
        [pictures addObject:[NSData dataWithBytes:canvas.pixels length:(NSUInteger)(canvas.width * canvas.height * 4)]];
        YTCanvasFree(canvas);
    }
    YTAssert([pictures count] == 4);
}

static void TheHeaderIsReadable(void) {
    for (int i = 0; i < YTThemeCount; i++) {
        YTTheme theme = YTThemeWithID(i);
        YTCanvas canvas = YTCanvasMake(384, 38);
        YTDrawHeader(canvas, theme, 100, YTPoseIdle);
        // The title is written at the left, straight on the sky.
        for (int y = 0; y < 34; y++) YTAssert(Contrast(theme.text, At(canvas, 20, y)) >= 4.5);
        YTCanvasFree(canvas);
    }
}

void YTRunArtTests(void) {
    TheHeaderIsReadable();
    EveryThemeIsReadable();
    UnknownThemesGiveTheFirst();
    DrawingStaysInsideTheCanvas();
    KeysGoDownWhenPressed();
    IconsAreWholeRectangles();
    PosesDiffer();
}
