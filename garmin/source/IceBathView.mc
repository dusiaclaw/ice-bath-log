using Toybox.Graphics;
using Toybox.WatchUi;

// One screen per state. Everything is placed relative to the screen size so
// the same code fits the vivoactive 4 (260 px) and fenix models (240-454 px).
class IceBathView extends WatchUi.View {

    const ICE = Graphics.COLOR_BLUE;
    const HR = Graphics.COLOR_RED;
    const DIM = Graphics.COLOR_LT_GRAY;

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc) {
        var m = gModel;
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        if (m == null) {
            return;
        }
        if (m.state == ST_IDLE) {
            drawIdle(dc, m, w, h);
        } else if (m.state == ST_PREP) {
            drawPrep(dc, m, w, h);
        } else if (m.state == ST_WATER) {
            drawWater(dc, m, w, h);
        } else {
            drawDone(dc, m, w, h);
        }
    }

    hidden function drawIdle(dc, m, w, h) {
        var cx = w / 2;
        text(dc, cx, h * 0.17, Graphics.FONT_SMALL, ICE, "ICE BATH");
        text(dc, cx, h * 0.30, Graphics.FONT_XTINY, DIM, Settings.name());
        text(dc, cx, h * 0.45, Graphics.FONT_MEDIUM, Graphics.COLOR_WHITE, "Press START");
        var line = "";
        if (Settings.prepSec() > 0) {
            line = "walk " + clock(Settings.prepSec());
        }
        if (Settings.targetSec() > 0) {
            line += (line.length() > 0 ? "  /  " : "") + "goal " + clock(Settings.targetSec());
        }
        text(dc, cx, h * 0.58, Graphics.FONT_XTINY, DIM, line);
        drawHr(dc, cx, h * 0.71, m.hr, Graphics.FONT_SMALL);

        var q = Queue.size();
        var st = gUploader != null ? gUploader.status : "";
        var msg = st;
        if (q > 0) {
            msg = q.toString() + (q == 1 ? " dip" : " dips") + " to upload";
            if (st.length() > 0 && !st.equals("Uploaded")) {
                msg = msg + "\n" + st;
            }
        }
        text(dc, cx, h * 0.85, Graphics.FONT_XTINY, DIM, msg);
    }

    hidden function drawPrep(dc, m, w, h) {
        var cx = w / 2;
        text(dc, cx, h * 0.20, Graphics.FONT_SMALL, ICE, "WALK TO WATER");
        text(dc, cx, h * 0.43, Graphics.FONT_NUMBER_THAI_HOT, Graphics.COLOR_WHITE, clock(m.prepLeft));
        drawHr(dc, cx, h * 0.67, m.hr, Graphics.FONT_NUMBER_MILD);
        text(dc, cx, h * 0.84, Graphics.FONT_XTINY, DIM, "START = in now");
    }

    hidden function drawWater(dc, m, w, h) {
        var cx = w / 2;
        var t = Settings.targetSec();
        var colour = m.targetHit ? Graphics.COLOR_GREEN : ICE;

        // ring around the edge fills up towards the target time
        if (t > 0) {
            var r = (w < h ? w : h) / 2 - 5;
            dc.setPenWidth(8);
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(cx, h / 2, r);
            dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
            if (m.waterSec >= t) {
                dc.drawCircle(cx, h / 2, r);
            } else if (m.waterSec > 0) {
                var end = 90 - 360 * m.waterSec / t;
                dc.drawArc(cx, h / 2, r, Graphics.ARC_CLOCKWISE, 90, end);
            }
            dc.setPenWidth(1);
        }

        text(dc, cx, h * 0.21, Graphics.FONT_SMALL, colour, m.targetHit ? "GOAL REACHED" : "IN THE WATER");
        text(dc, cx, h * 0.44, Graphics.FONT_NUMBER_THAI_HOT, Graphics.COLOR_WHITE, clock(m.waterSec));
        drawHr(dc, cx, h * 0.68, m.hr, Graphics.FONT_NUMBER_MILD);
        text(dc, cx, h * 0.84, Graphics.FONT_XTINY, DIM, "START = out");
    }

    hidden function drawDone(dc, m, w, h) {
        var cx = w / 2;
        text(dc, cx, h * 0.18, Graphics.FONT_SMALL, Graphics.COLOR_GREEN, "DONE");
        text(dc, cx, h * 0.38, Graphics.FONT_NUMBER_MEDIUM, Graphics.COLOR_WHITE, clock(m.waterSec));
        var s = m.hrStats();
        var line = s[0] == null
            ? "no heart rate"
            : "avg " + s[0] + "  max " + s[2] + "  min " + s[1];
        text(dc, cx, h * 0.57, Graphics.FONT_XTINY, HR, line);
        if (s[0] != null && m.hrCoverage() < 70) {
            text(dc, cx, h * 0.66, Graphics.FONT_XTINY, DIM, "HR " + m.hrCoverage() + "% of the time");
        }
        text(dc, cx, h * 0.79, Graphics.FONT_XTINY, Graphics.COLOR_WHITE, "START = save");
        text(dc, cx, h * 0.88, Graphics.FONT_XTINY, DIM, "BACK = discard");
    }

    hidden function drawHr(dc, cx, y, hr, font) {
        var v = hr == null ? "--" : hr.toString();
        text(dc, cx, y, font, HR, v);
        var half = dc.getTextWidthInPixels(v, font) / 2;
        dc.setColor(DIM, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + half + 4, y, Graphics.FONT_XTINY, "bpm",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    hidden function text(dc, x, y, font, colour, s) {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, s, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    hidden function clock(sec) {
        if (sec < 0) { sec = 0; }
        return (sec / 60) + ":" + (sec % 60).format("%02d");
    }
}
