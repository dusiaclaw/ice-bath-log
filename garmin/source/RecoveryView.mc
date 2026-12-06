using Toybox.Graphics;
using Toybox.System;
using Toybox.WatchUi;

// After STOP: heart-rate recovery countdown. The heart rate is recorded every
// second (see DipModel.onTick) until the time is up or the top button ends it.
class RecoveryView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    // Back from the "discard?" question: leave if the dip is gone, or go on to
    // the result if the time ran out meanwhile.
    function onShow() {
        if (gModel.state == ST_DONE) {
            WatchUi.switchToView(new DoneView(), new DoneDelegate(), WatchUi.SLIDE_IMMEDIATE);
        } else if (gModel.state != ST_RECOVERY) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function onUpdate(dc) {
        var m = gModel;
        var w = dc.getWidth();
        var h = dc.getHeight();
        Ui.clear(dc);
        if (m.state != ST_RECOVERY) {
            return;
        }
        var cx = w / 2;
        var left = m.recTarget - m.postSamples.size();
        Ui.text(dc, cx, h * 0.20, Graphics.FONT_SMALL, Ui.ICE, "RECOVERY");
        Ui.text(dc, cx, h * 0.43, Graphics.FONT_NUMBER_THAI_HOT, Graphics.COLOR_WHITE, Ui.clock(left));
        var v = m.hr == null ? "--" : m.hr.toString();
        Ui.text(dc, cx, h * 0.68, Graphics.FONT_NUMBER_MILD, Ui.HR, v);
        var half = dc.getTextWidthInPixels(v, Graphics.FONT_NUMBER_MILD) / 2;
        dc.setColor(Ui.DIM, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + half + 4, h * 0.68, Graphics.FONT_TINY, "bpm",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        if (m.backSec != null) {
            Ui.text(dc, cx, h * 0.85, Graphics.FONT_TINY, Graphics.COLOR_GREEN,
                "Baseline in " + Ui.clock(m.backSec));
        } else if (m.baseline != null) {
            Ui.text(dc, cx, h * 0.85, Graphics.FONT_TINY, Ui.DIM, "Baseline " + m.baseline.toString());
        } else {
            Ui.text(dc, cx, h * 0.85, Graphics.FONT_TINY, Ui.DIM, "Top: finish now");
        }
    }
}

class RecoveryDelegate extends WatchUi.BehaviorDelegate {

    hidden var shownMs;

    function initialize() {
        BehaviorDelegate.initialize();
        shownMs = System.getTimer();
    }

    // The STOP press (or a bounce of it) must not also end the recovery: ignore
    // the first second. Only the difference is used (getTimer can be negative).
    hidden function tooSoon() {
        var d = System.getTimer() - shownMs;
        return d >= 0 && d < 1000;
    }

    // A tap on the screen also arrives as "select" (first). Ignore it here, so
    // taps reach onTap and the button reaches onKey(KEY_ENTER).
    function onSelect() {
        return false;
    }

    function onKey(evt) {
        if (evt.getKey() == WatchUi.KEY_ENTER) {
            if (!tooSoon()) {
                gModel.endRecovery(false);
            }
            return true;
        }
        return false;
    }

    // BACK asks before throwing the dip away, like on the result screen.
    function onBack() {
        if (gModel.state != ST_RECOVERY) {
            return true;
        }
        gModel.dialogOpen = true;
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
