using Toybox.Graphics;
using Toybox.System;
using Toybox.WatchUi;

// After STOP: total time, heart-rate curve, save or discard.
class DoneView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    // Back from the "discard?" question after YES: nothing left to show here.
    function onShow() {
        if (gModel.state != ST_DONE) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function onUpdate(dc) {
        var m = gModel;
        var w = dc.getWidth();
        var h = dc.getHeight();
        Ui.clear(dc);
        if (m.state != ST_DONE) {
            return;
        }
        var cx = w / 2;
        Ui.text(dc, cx, h * 0.14, Graphics.FONT_NUMBER_MEDIUM, Graphics.COLOR_WHITE, Ui.clock(m.waterSec));
        var s = m.hrStats();
        drawCurve(dc, m.samples, s[1], s[2], w, h);
        var line = s[0] == null
            ? "no heart rate"
            : "avg " + s[0] + "  max " + s[2] + "  min " + s[1];
        Ui.text(dc, cx, h * 0.66, Graphics.FONT_TINY, Ui.HR, line);
        Ui.text(dc, cx, h * 0.78, Graphics.FONT_TINY, Graphics.COLOR_WHITE, "Top: save");
        Ui.text(dc, cx, h * 0.88, Graphics.FONT_TINY, Ui.DIM, "Bottom: discard");
    }

    hidden function drawCurve(dc, samples, lo, hi, w, h) {
        var n = samples.size();
        if (lo == null || n < 2) {
            return;
        }
        var x0 = (w * 0.16).toNumber();
        var x1 = (w * 0.84).toNumber();
        var y0 = (h * 0.26).toNumber();
        var y1 = (h * 0.58).toNumber();
        var span = hi - lo;
        if (span < 10) {            // flat curve: keep it from filling the box
            var mid = (hi + lo) / 2;
            lo = mid - 5;
            span = 10;
        }
        var pad = (y1 - y0) / 10;
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(x0, y1 + 2, x1, y1 + 2);
        dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);   // bright on the dark screen
        dc.setPenWidth(3);
        var px = -1;
        var py = 0;
        for (var i = 0; i < n; i++) {
            var v = samples[i];
            if (v <= 0) {
                continue;
            }
            var x = x0 + (x1 - x0) * i / (n - 1);
            var y = y1 - pad - (y1 - y0 - 2 * pad) * (v - lo) / span;
            if (px >= 0) {
                dc.drawLine(px, py, x, y);
            } else {
                dc.drawPoint(x, y);
            }
            px = x;
            py = y;
        }
        dc.setPenWidth(1);
    }
}

class DoneDelegate extends WatchUi.BehaviorDelegate {

    hidden var shownMs;

    function initialize() {
        BehaviorDelegate.initialize();
        shownMs = System.getTimer();
    }

    // The STOP press (or a bounce of it) must not also count as SAVE: ignore the
    // first second. Only the difference is used (getTimer can be negative).
    hidden function tooSoon() {
        var d = System.getTimer() - shownMs;
        return d >= 0 && d < 1000;
    }

    // After "discard? YES" the dip is gone: if this screen is still up, any button leaves.
    hidden function gone() {
        if (gModel.state != ST_DONE) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            return true;
        }
        return false;
    }

    hidden function save() {
        if (gone() || tooSoon()) {
            return true;
        }
        gModel.save();
        var u = new UploadView(gModel.lastDipId);
        WatchUi.switchToView(u, new UploadDelegate(u), WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

    // A tap on the screen also arrives as "select" (first). Ignore it here, so
    // taps reach onTap (which knows where you tapped) and the button reaches
    // onKey(KEY_ENTER).
    function onSelect() {
        return false;
    }

    function onKey(evt) {
        if (evt.getKey() == WatchUi.KEY_ENTER) {
            return save();
        }
        return false;
    }

    function onBack() {
        if (gone()) {
            return true;
        }
        WatchUi.pushView(
            new WatchUi.Confirmation("Discard this dip?"),
            new DiscardDelegate(),
            WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

    function onTap(evt) {
        return true;
    }

    function onSwipe(evt) {
        return true;
    }
}

class DiscardDelegate extends WatchUi.ConfirmationDelegate {

    function initialize() {
        ConfirmationDelegate.initialize();
    }

    function onResponse(response) {
        gModel.dialogOpen = false;
        if (response == WatchUi.CONFIRM_YES) {
            gModel.discard();     // DoneView.onShow then closes itself
        }
        return true;
    }
}
