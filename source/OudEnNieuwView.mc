import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

// Progress towards the step goal, in percent:
//    0 -  45  nine oliebollen land on the plate, one per 5 %
//   45 -  68  krenten appear, one oliebol at a time
//   70        poedersuiker
//   72 -  98  the champagne glass fills up
//  100        fireworks
// The rim is a fuse that burns clockwise towards 12 o'clock.
class OudEnNieuwView extends WatchUi.WatchFace {

    const BALLS = 9;
    const FRAME_MS = 125;

    // Every coordinate below is for a 416 px screen and is scaled by mS.
    var mS = 1.0;
    var mAsleep = false;
    var mTimer = null;
    var mFrame = 0;

    var mBg = null;
    var mPlate = null;
    var mGlass = null;
    var mWine = null;
    var mPlain = [];
    var mKrent = [];
    var mSugar = [];
    var mDigits = [];
    var mDim = [];
    var mColon = null;
    var mColonDim = null;
    var mFontS = null;
    var mFontM = null;
    var mFontL = null;

    var mBallX = [89, 131, 173, 215, 110, 152, 194, 131, 173];
    var mBallY = [289, 289, 289, 289, 254, 254, 254, 219, 219];
    var mBurstX = [84, 332, 208, 62, 352];
    var mBurstY = [118, 108, 70, 212, 206];
    var mBurstColor = [0xFFC93C, 0xFF5470, 0x6FE3FF, 0x9CFF8F, 0xFF9AF2];
    var mDays = ["zo", "ma", "di", "wo", "do", "vr", "za"];
    var mMonths = ["jan", "feb", "mrt", "apr", "mei", "jun", "jul", "aug", "sep", "okt", "nov", "dec"];

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc) {
        mS = dc.getWidth() / 416.0;
        mBg = WatchUi.loadResource(Rez.Drawables.Bg);
        mPlate = WatchUi.loadResource(Rez.Drawables.Plate);
        mGlass = WatchUi.loadResource(Rez.Drawables.Glass);
        mWine = WatchUi.loadResource(Rez.Drawables.Wine);
        mPlain = [
            WatchUi.loadResource(Rez.Drawables.Plain0),
            WatchUi.loadResource(Rez.Drawables.Plain1),
            WatchUi.loadResource(Rez.Drawables.Plain2)
        ];
        mKrent = [
            WatchUi.loadResource(Rez.Drawables.Krent0),
            WatchUi.loadResource(Rez.Drawables.Krent1),
            WatchUi.loadResource(Rez.Drawables.Krent2)
        ];
        mSugar = [
            WatchUi.loadResource(Rez.Drawables.Sugar0),
            WatchUi.loadResource(Rez.Drawables.Sugar1),
            WatchUi.loadResource(Rez.Drawables.Sugar2)
        ];
        mDigits = [
            WatchUi.loadResource(Rez.Drawables.D0),
            WatchUi.loadResource(Rez.Drawables.D1),
            WatchUi.loadResource(Rez.Drawables.D2),
            WatchUi.loadResource(Rez.Drawables.D3),
            WatchUi.loadResource(Rez.Drawables.D4),
            WatchUi.loadResource(Rez.Drawables.D5),
            WatchUi.loadResource(Rez.Drawables.D6),
            WatchUi.loadResource(Rez.Drawables.D7),
            WatchUi.loadResource(Rez.Drawables.D8),
            WatchUi.loadResource(Rez.Drawables.D9)
        ];
        mDim = [
            WatchUi.loadResource(Rez.Drawables.N0),
            WatchUi.loadResource(Rez.Drawables.N1),
            WatchUi.loadResource(Rez.Drawables.N2),
            WatchUi.loadResource(Rez.Drawables.N3),
            WatchUi.loadResource(Rez.Drawables.N4),
            WatchUi.loadResource(Rez.Drawables.N5),
            WatchUi.loadResource(Rez.Drawables.N6),
            WatchUi.loadResource(Rez.Drawables.N7),
            WatchUi.loadResource(Rez.Drawables.N8),
            WatchUi.loadResource(Rez.Drawables.N9)
        ];
        mColon = WatchUi.loadResource(Rez.Drawables.DColon);
        mColonDim = WatchUi.loadResource(Rez.Drawables.NColon);
        mFontS = pickFont(23, Graphics.FONT_XTINY);
        mFontM = pickFont(27, Graphics.FONT_XTINY);
        mFontL = pickFont(32, Graphics.FONT_TINY);
    }

    function pickFont(size, fallback) {
        var font = Graphics.getVectorFont({
            :face => ["RobotoCondensedBold", "RobotoRegular"],
            :size => px(size)
        });
        if (font == null) {
            return fallback;
        }
        return font;
    }

    function px(v) {
        return Math.round(v * mS).toNumber();
    }

    // ---- power states -------------------------------------------------

    function onShow() {
        startTimer();
    }

    function onHide() {
        stopTimer();
    }

    function onExitSleep() {
        mAsleep = false;
        mFrame = 0;
        startTimer();
        WatchUi.requestUpdate();
    }

    function onEnterSleep() {
        mAsleep = true;
        stopTimer();
        WatchUi.requestUpdate();
    }

    function startTimer() {
        if (mTimer == null && !mAsleep) {
            mTimer = new Timer.Timer();
            mTimer.start(method(:onTick), FRAME_MS, true);
        }
    }

    function stopTimer() {
        if (mTimer != null) {
            mTimer.stop();
            mTimer = null;
        }
    }

    function onTick() as Void {
        mFrame += 1;
        WatchUi.requestUpdate();
    }

    // ---- drawing ------------------------------------------------------

    function onUpdate(dc) {
        var clock = System.getClockTime();
        var settings = System.getDeviceSettings();
        var hour = clock.hour;
        if (!settings.is24Hour) {
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }

        dc.clearClip();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);

        if (mAsleep) {
            // Always-on mode: thin dim outlines only, moved every minute
            // so that no pixel stays lit (AMOLED burn-in protection).
            var dx = ((clock.min * 7) % 25) - 12;
            var dy = ((clock.min * 11) % 41) - 20;
            drawTime(dc, hour, clock.min, dx, 82 + dy, mDim, mColonDim);
            return;
        }

        var info = ActivityMonitor.getInfo();
        var steps = info.steps;
        var goal = info.stepGoal;
        if (steps == null) {
            steps = 0;
        }
        if (goal == null || goal <= 0) {
            goal = 10000;
        }
        var pct = steps * 100.0 / goal;
        if (pct > 100.0) {
            pct = 100.0;
        }

        var date = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var month = date.month as Number;
        var day = date.day as Number;
        var weekday = date.day_of_week as Number;
        // Steps reset at midnight, so the first hour of the year always
        // gets its fireworks, whatever the step count is.
        var newYear = (month == 1 && day == 1 && clock.hour == 0);

        dc.drawBitmap(0, 0, mBg);
        if (steps >= goal || newYear) {
            drawFireworks(dc);
        }

        drawOliebollen(dc, pct);
        drawChampagne(dc, pct);
        drawFuse(dc, pct);
        drawTime(dc, hour, clock.min, 0, 82, mDigits, mColon);

        text(dc, 36, mFontS, 0xB9C4E6, mDays[weekday - 1] + " " + day + " " + mMonths[month - 1]);
        text(dc, 63, mFontM, 0xFFD36B, countdown(month, day, date.year as Number, clock));
        if (steps >= goal) {
            text(dc, 188, mFontL, 0xFFFFFF, "Proost! " + dots(steps));
        } else {
            text(dc, 188, mFontL, 0xFFFFFF, dots(steps) + " / " + dots(goal));
        }
    }

    function text(dc, y, font, color, str) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(208), px(y), font, str,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // 12345 -> "12.345"
    function dots(n) {
        if (n < 1000) {
            return n.format("%d");
        }
        return (n / 1000).toNumber().format("%d") + "." + (n % 1000).format("%03d");
    }

    function countdown(month, day, year, clock) {
        if (month == 1 && day <= 7) {
            return "Gelukkig " + year.format("%d") + "!";
        }
        if (month == 12 && day == 31) {
            var left = 1440 - (clock.hour * 60 + clock.min);
            if (left <= 60) {
                return "nog " + left.format("%d") + " min!";
            }
            return "nog " + (left / 60).toNumber().format("%d") + "u" + (left % 60).format("%02d");
        }
        if (month == 12 && day == 30) {
            return "morgen!";
        }
        if (month == 12) {
            return "nog " + (31 - day).format("%d") + " dagen";
        }
        return "Oud & Nieuw";
    }

    function drawTime(dc, hour, min, dx, y, digits, colon) {
        var x = 79 + dx;
        dc.drawBitmap(px(x), px(y), digits[(hour / 10).toNumber()]);
        dc.drawBitmap(px(x + 58), px(y), digits[hour % 10]);
        dc.drawBitmap(px(x + 116), px(y), colon);
        dc.drawBitmap(px(x + 142), px(y), digits[(min / 10).toNumber()]);
        dc.drawBitmap(px(x + 200), px(y), digits[min % 10]);
    }

    function drawOliebollen(dc, pct) {
        dc.drawBitmap(px(78), px(322), mPlate);
        for (var i = 0; i < BALLS; i += 1) {
            if (pct < (i + 1) * 5) {
                break;
            }
            var sprites = mPlain;
            if (pct >= 70) {
                sprites = mSugar;
            } else if (pct >= 45 + (i + 1) * 2.5) {
                sprites = mKrent;
            }
            dc.drawBitmap(px(mBallX[i]), px(mBallY[i]), sprites[(i * 2) % 3]);
        }
    }

    function drawChampagne(dc, pct) {
        // The bowl of the glass runs from y = 232 (full) to y = 306 (empty).
        var fill = (pct - 72) / 26.0;
        if (fill > 1.0) {
            fill = 1.0;
        }
        if (fill > 0.0) {
            var top = 306 - 74 * fill;
            dc.setClip(px(280), px(top), px(64), px(350 - top));
            dc.drawBitmap(px(280), px(222), mWine);
            dc.setColor(0xFFF6D0, Graphics.COLOR_TRANSPARENT);
            for (var i = 0; i < 6; i += 1) {
                var rise = (mFrame * 3 + i * 13) % 70;
                var by = 303 - rise;
                if (by > top + 2) {
                    dc.fillCircle(px(312 + ((i * 7) % 15) - 7), px(by), px(1.6));
                }
            }
            dc.clearClip();
        }
        dc.drawBitmap(px(280), px(222), mGlass);
    }

    function drawFuse(dc, pct) {
        var c = px(208);
        var r = px(201);
        dc.setPenWidth(px(5));
        dc.setColor(0x4A3F39, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(c, c, r);
        if (pct < 0.5) {
            return;
        }
        dc.setColor(0xFFA62B, Graphics.COLOR_TRANSPARENT);
        if (pct >= 100.0) {
            dc.drawCircle(c, c, r);
            return;
        }
        dc.drawArc(c, c, r, Graphics.ARC_CLOCKWISE, 90, 90 - (pct * 3.6));

        // The burning tip.
        var a = Math.toRadians(pct * 3.6 - 90);
        var x = c + r * Math.cos(a);
        var y = c + r * Math.sin(a);
        dc.setPenWidth(px(2));
        dc.setColor(0xFFE9A0, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 7; i += 1) {
            var b = i * 0.9 + mFrame * 0.7;
            var len = (8 + ((mFrame * 5 + i * 7) % 9)) * mS;
            dc.drawLine(x, y, x + len * Math.cos(b), y + len * Math.sin(b));
        }
        dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, px(4));
    }

    function drawFireworks(dc) {
        for (var i = 0; i < 5; i += 1) {
            var t = (mFrame + i * 5) % 24;
            if (t >= 20) {
                continue;
            }
            var bx = mBurstX[i];
            var by = mBurstY[i];
            if (t < 5) {
                // Rocket on its way up.
                var ry = by + (5 - t) * 26;
                dc.setPenWidth(px(3));
                dc.setColor(0xFFE9A0, Graphics.COLOR_TRANSPARENT);
                dc.drawLine(px(bx), px(ry), px(bx), px(ry + 16));
                continue;
            }
            var age = (t - 4) / 15.0;
            var outer = 78 * (1 - (1 - age) * (1 - age));
            var inner = outer * (0.35 + 0.55 * age);
            var drop = 20 * age * age;
            dc.setColor(mBurstColor[i], Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(px(age < 0.6 ? 5 : 3));
            for (var k = 0; k < 14; k += 1) {
                var a = k * 0.4488 + i;
                var ca = Math.cos(a);
                var sa = Math.sin(a);
                dc.drawLine(px(bx + inner * ca), px(by + inner * sa + drop),
                    px(bx + outer * ca), px(by + outer * sa + drop));
                if (age > 0.5 && (k + mFrame) % 2 == 0) {
                    dc.fillCircle(px(bx + outer * 1.12 * ca), px(by + outer * 1.12 * sa + drop), px(3));
                }
            }
        }
    }
}
