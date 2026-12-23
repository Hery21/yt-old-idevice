#import "YTArt.h"

YTCanvas YTCanvasMake(int width, int height) {
    YTCanvas canvas = { MAX(width, 1), MAX(height, 1), NULL };
    canvas.pixels = calloc((size_t)canvas.width * (size_t)canvas.height, 4);
    return canvas;
}

void YTCanvasFree(YTCanvas canvas) {
    free(canvas.pixels);
}

void YTFill(YTCanvas canvas, int x, int y, int width, int height, YTColor color) {
    int right = MIN(x + width, canvas.width), bottom = MIN(y + height, canvas.height);
    for (int row = MAX(y, 0); row < bottom; row++) {
        for (int column = MAX(x, 0); column < right; column++) {
            uint8_t *pixel = canvas.pixels + 4 * (row * canvas.width + column);
            pixel[0] = (uint8_t)(color >> 16);
            pixel[1] = (uint8_t)(color >> 8);
            pixel[2] = (uint8_t)color;
            pixel[3] = 255;
        }
    }
}

void YTFillStepped(YTCanvas canvas, int x, int y, int width, int height, YTColor color) {
    YTFill(canvas, x + 2, y, width - 4, height, color);
    YTFill(canvas, x + 1, y + 1, width - 2, height - 2, color);
    YTFill(canvas, x, y + 2, width, height - 4, color);
}

#pragma mark - Icons

static const char *const Icons[YTIconCount][13] = {
    [YTIconBack] = { "....##", "...##.", "..##..", ".##...", "..##..", "...##.", "....##" },
    [YTIconSearch] = { "..####....", ".#....#...", "#......#..", "#......#..", "#......#..", ".#....#...", "..#####...",
                       "......##..", ".......##.", "........##" },
    [YTIconSetup] = { ".######.", "########", "#.####.#", "########", "##....##", "########", ".######." },
    [YTIconKept] = { "########", "#......#", "#......#", "#......#", "#......#", "#..##..#", "#.#..#.#", "##....##", "#......#" },
    [YTIconClose] = { "##....##", ".##..##.", "..####..", "...##...", "..####..", ".##..##.", "##....##" },
    [YTIconPlay] = { "##......", "####....", "######..", "########", "########", "######..", "####....", "##......" },
    [YTIconPause] = { "###..###", "###..###", "###..###", "###..###", "###..###", "###..###", "###..###", "###..###" },
    [YTIconBackward] = { "..#.....", ".##.....", "#######.", ".##....#", "..#....#", ".......#", ".######." },
    [YTIconExpand] = { "###..###", "#......#", "#......#", "........", "........", "#......#", "#......#", "###..###" },
    [YTIconShrink] = { "..#..#..", "..#..#..", "###..###", "........", "........", "###..###", "..#..#..", "..#..#.." },
    [YTIconMinimise] = { "##########", "#........#", "#........#", "#...#####.", "#...#####.", "###.#####.", "....#####." },
    [YTIconForward] = { ".....#..", ".....##.", ".#######", "#....##.", "#....#..", "#.......", ".######." },
};

int YTIconWidth(YTIcon icon) {
    return (int)strlen(Icons[icon][0]);
}

int YTIconHeight(YTIcon icon) {
    int height = 0;
    while (Icons[icon][height]) height++;
    return height;
}

void YTDrawIcon(YTCanvas canvas, YTIcon icon, int x, int y, YTColor color) {
    for (int row = 0; Icons[icon][row]; row++) {
        for (int column = 0; Icons[icon][row][column]; column++) {
            if (Icons[icon][row][column] == '#') YTFill(canvas, x + column, y + row, 1, 1, color);
        }
    }
}

#pragma mark - Parts

void YTDrawKey(YTCanvas canvas, YTTheme theme, YTColor face, BOOL pressed) {
    if (!pressed) YTFillStepped(canvas, 0, 2, canvas.width, canvas.height - 2, theme.line);
    YTFillStepped(canvas, 0, pressed ? 2 : 0, canvas.width, canvas.height - 2, face);
}

void YTDrawPanel(YTCanvas canvas, YTTheme theme, int barHeight) {
    YTFillStepped(canvas, 0, 0, canvas.width, canvas.height, theme.line);
    YTFillStepped(canvas, 2, 2, canvas.width - 4, canvas.height - 4, theme.background);
    YTFillStepped(canvas, 2, 2, canvas.width - 4, barHeight, theme.bar);
    YTFill(canvas, 2, 2 + barHeight / 2, canvas.width - 4, barHeight - barHeight / 2, theme.bar);
}

void YTDrawSwitch(YTCanvas canvas, YTTheme theme, BOOL on) {
    int knob = canvas.height - 4;
    YTFillStepped(canvas, 0, 0, canvas.width, canvas.height, theme.line);
    YTFillStepped(canvas, 1, 1, canvas.width - 2, canvas.height - 2, on ? theme.accent : theme.track);
    YTFillStepped(canvas, on ? canvas.width - 2 - knob : 2, 2, knob, knob, theme.line);
    YTFillStepped(canvas, on ? canvas.width - 1 - knob : 3, 3, knob - 2, knob - 2, theme.rabbit);
}

#pragma mark - The rabbit

static void DrawStraightEar(YTCanvas canvas, YTTheme theme, int x, int bodyTop, int height) {
    YTFillStepped(canvas, x, bodyTop - height + 2, 12, height + 2, theme.line);
    YTFill(canvas, x + 2, bodyTop - height + 4, 8, height, theme.rabbit);
    YTFill(canvas, x + 5, bodyTop - height + 7, 3, height - 7, theme.rabbitShade);
}

/// An ear that goes up by `height` and then to the right, like a bent antenna.
static void DrawBentEar(YTCanvas canvas, YTTheme theme, int x, int bodyTop, int height) {
    YTFillStepped(canvas, x, bodyTop - height, 12, height + 4, theme.line);
    YTFillStepped(canvas, x, bodyTop - height - 2, 24, 12, theme.line);
    YTFill(canvas, x + 2, bodyTop - height, 20, 8, theme.rabbit);
    YTFill(canvas, x + 2, bodyTop - height + 2, 8, height + 2, theme.rabbit);
    YTFill(canvas, x + 11, bodyTop - height + 3, 9, 3, theme.rabbitShade);
}

static void DrawZ(YTCanvas canvas, int x, int y, YTColor color) {
    YTFill(canvas, x, y, 5, 1, color);
    for (int i = 0; i < 3; i++) YTFill(canvas, x + 3 - i, y + 1 + i, 1, 1, color);
    YTFill(canvas, x, y + 4, 5, 1, color);
}

void YTDrawRabbit(YTCanvas canvas, YTTheme theme, int x, int ground, YTPose pose) {
    int top = ground - 36;
    DrawStraightEar(canvas, theme, x + 7, top, pose == YTPoseFailed ? 12 : 24);
    if (pose == YTPoseLooking) {
        DrawStraightEar(canvas, theme, x + 28, top, 24);
    } else {
        DrawBentEar(canvas, theme, x + 28, top, pose == YTPoseIdle ? 12 : 6);
    }

    YTFillStepped(canvas, x, top, 48, 36, theme.line);
    YTFillStepped(canvas, x + 2, top + 2, 44, 32, theme.rabbit);
    YTFill(canvas, x + 40, top + 4, 6, 28, theme.rabbitShade);
    for (int foot = x + 7; foot <= x + 27; foot += 20) {
        YTFill(canvas, foot + 1, ground - 7, 12, 1, theme.line);
        YTFill(canvas, foot, ground - 6, 1, 4, theme.line);
        YTFill(canvas, foot + 13, ground - 6, 1, 4, theme.line);
        YTFill(canvas, foot + 1, ground - 6, 12, 4, theme.rabbit);
    }

    if (pose == YTPoseAsleep) {
        YTFill(canvas, x + 11, top + 14, 6, 2, theme.line);
        YTFill(canvas, x + 28, top + 14, 6, 2, theme.line);
        DrawZ(canvas, x + 56, top - 14, theme.text);
        DrawZ(canvas, x + 64, top - 24, theme.text);
    } else {
        int glance = pose == YTPoseLooking ? 2 : 0;
        YTFill(canvas, x + 12 + glance, top + 11, 4, 4, theme.line);
        YTFill(canvas, x + 29 + glance, top + 11, 4, 4, theme.line);
    }
    YTFill(canvas, x + 18 + (pose == YTPoseLooking ? 2 : 0), top + 20, 9, 2, theme.line);
}

void YTDrawHandle(YTCanvas canvas, YTTheme theme, int x, int y, BOOL asleep) {
    for (int ear = x - 4; ear <= x + 2; ear += 6) {
        YTFill(canvas, ear - 1, y - 11, 5, 7, theme.line);
        YTFill(canvas, ear, y - 10, 3, 6, theme.rabbit);
    }
    YTFillStepped(canvas, x - 6, y - 6, 13, 13, theme.line);
    YTFillStepped(canvas, x - 5, y - 5, 11, 11, theme.rabbit);
    int eyeHeight = asleep ? 1 : 2;
    YTFill(canvas, x - 3, y - 1, 2, eyeHeight, theme.line);
    YTFill(canvas, x + 2, y - 1, 2, eyeHeight, theme.line);
}

#pragma mark - The rooftop

static void DrawCloud(YTCanvas canvas, YTTheme theme, int x, int y) {
    YTFill(canvas, x + 18, y, 18, 5, theme.cloud);
    YTFill(canvas, x + 8, y + 4, 40, 6, theme.cloud);
    YTFill(canvas, x, y + 9, 64, 6, theme.cloud);
}

void YTDrawRooftop(YTCanvas canvas, YTTheme theme, YTPose pose) {
    int width = canvas.width, height = canvas.height;
    for (int band = 0; band < 4; band++) {
        // Lower bands are narrower. A dotted line leads from one to the next.
        static const int starts[] = { 0, 33, 58, 78 };
        int top = height * starts[band] / 100;
        YTFill(canvas, 0, top, width, height - top, theme.sky[band]);
        for (int x = 0; band && x < width; x += 2) YTFill(canvas, x, top - 1, 1, 1, theme.sky[band]);
    }
    int base = height - 4;
    DrawCloud(canvas, theme, width / 10, height - 59);
    DrawCloud(canvas, theme, width * 77 / 100, height - 65);
    YTFill(canvas, width * 36 / 100, height - 38, 34, 4, theme.cloud);
    YTFill(canvas, width * 36 / 100 + 8, height - 41, 16, 3, theme.cloud);

    YTFill(canvas, 0, base - 10, 36, 10, theme.farRoofs);
    YTFill(canvas, 36, base - 18, 22, 18, theme.farRoofs);
    YTFill(canvas, 58, base - 5, 40, 5, theme.farRoofs);
    YTFill(canvas, width - 66, base - 15, 30, 15, theme.farRoofs);
    YTFill(canvas, width - 36, base - 7, 36, 7, theme.farRoofs);
    YTFill(canvas, 0, base, width, 4, theme.line);
    YTDrawRabbit(canvas, theme, width * 56 / 100, base, pose);
}

void YTDrawHeader(YTCanvas canvas, YTTheme theme, int x, YTPose pose) {
    int width = canvas.width, height = canvas.height;
    YTFill(canvas, 0, 0, width, height, theme.bar);
    // Only the ears and eyes look over the edge.
    YTDrawRabbit(canvas, theme, x, height + 18, pose);
    YTFill(canvas, 0, height - 1, width, 1, theme.line);
}
