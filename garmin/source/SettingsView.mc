using Toybox.Graphics;
using Toybox.Lang;
using Toybox.System;
using Toybox.WatchUi;

enum {
    SET_PREP,
    SET_TARGET,
    SET_RECOVERY
}

// Three rows: walk-to-water time, time in the water, recovery time.
class SettingsView extends WatchUi.View {

    var sel = 0;

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        Ui.clear(dc);
        var cx = w / 2;
        Ui.text(dc, cx, h * 0.10, Graphics.FONT_SMALL, Ui.ICE, "SETTINGS");
        var labels = ["Baseline + walk", "Time in water", "Recovery"];
        var vals = [Settings.prepSec(), Settings.targetSec(), Settings.recoverySec()];
        for (var i = 0; i < 3; i++) {
            Ui.drawRow3(dc, w, h, i, sel == i);
            var c = Ui.rowCenter3(h, i);
            Ui.text(dc, cx, c - h * 0.052, Graphics.FONT_XTINY, Ui.DIM, labels[i]);
            Ui.text(dc, cx, c + h * 0.04, Graphics.FONT_SMALL, Graphics.COLOR_WHITE, Ui.clock(vals[i]));
        }
        Ui.text(dc, cx, h * 0.94, Graphics.FONT_XTINY, Ui.DIM, "Bottom: back");
    }
}

class SettingsDelegate extends WatchUi.BehaviorDelegate {

    hidden var view;

    // The view is passed in (WatchUi.getCurrentView() is missing on older firmware).
    function initialize(v) {
        BehaviorDelegate.initialize();
        view = v;
    }

    hidden function open(i) {
        var a = new AdjustView(i);
        WatchUi.pushView(a, new AdjustDelegate(a), WatchUi.SLIDE_LEFT);
        return true;
    }

    hidden function cur() {
        return view;
    }

    // A tap on the screen also arrives as "select" (first). Ignore it here, so
    // taps reach onTap (which knows where you tapped) and the button reaches
    // onKey(KEY_ENTER).
    function onSelect() {
        return false;
    }

    function onKey(evt) {
        var k = evt.getKey();
        if (k == WatchUi.KEY_ENTER) {
            return open(cur().sel);
        } else if (k == WatchUi.KEY_DOWN) {
            cur().sel = (cur().sel + 1) % 3;
            WatchUi.requestUpdate();
            return true;
        } else if (k == WatchUi.KEY_UP) {
            cur().sel = (cur().sel + 2) % 3;
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function onTap(evt) {
        var i = Ui.rowAt3(evt.getCoordinates()[1], System.getDeviceSettings().screenHeight);
        if (i >= 0) {
            cur().sel = i;
            return open(i);
        }
        return true;
    }

    function onSwipe(evt) {
        return false;      // swipe right = back (handled as onBack)
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}

// One value: label, big number, "-" on the left, "+" on the right.
class AdjustView extends WatchUi.View {

    var which;
    var value;
    hidden var step;
    hidden var lo;
    hidden var hi;

    function initialize(i) {
        View.initialize();
        which = i;
        if (i == SET_PREP) {
            value = Settings.prepSec();
            step = 5; lo = 0; hi = 300;
        } else if (i == SET_TARGET) {
            value = Settings.targetSec();
            step = 30; lo = 30; hi = 1200;
        } else {
            value = Settings.recoverySec();
            step = 30; lo = 0; hi = 600;
        }
        if (value < lo) { value = lo; }
        if (value > hi) { value = hi; }
    }

    function change(dir) {
        value += dir * step;
        if (value < lo) { value = lo; }
        if (value > hi) { value = hi; }
        WatchUi.requestUpdate();
    }

    function save() {
        if (which == SET_PREP) {
            Settings.setPrepSec(value);
        } else if (which == SET_TARGET) {
            Settings.setTargetSec(value);
        } else {
            Settings.setRecoverySec(value);
        }
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        Ui.clear(dc);
        var cx = w / 2;
        Ui.text(dc, cx, h * 0.16, Graphics.FONT_SMALL, Ui.ICE,
            which == SET_PREP ? "BASELINE + WALK" : (which == SET_TARGET ? "TIME IN WATER" : "RECOVERY"));
        Ui.text(dc, cx, h * 0.5, Graphics.FONT_NUMBER_MEDIUM, Graphics.COLOR_WHITE, Ui.clock(value));
        var cy = h / 2;
        var r = (w * 0.10).toNumber();
        var lx = (w * 0.13).toNumber();
        var rx = w - lx;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawCircle(lx, cy, r);
        dc.drawCircle(rx, cy, r);
        dc.setPenWidth(5);
        var a = r * 6 / 10;
        dc.drawLine(lx - a, cy, lx + a, cy);
        dc.drawLine(rx - a, cy, rx + a, cy);
        dc.drawLine(rx, cy - a, rx, cy + a);
        dc.setPenWidth(1);
        Ui.text(dc, cx, h * 0.80, Graphics.FONT_XTINY, Ui.DIM, "Top: save");
        Ui.text(dc, cx, h * 0.88, Graphics.FONT_XTINY, Ui.DIM, "Bottom: cancel");
    }
}

class AdjustDelegate extends WatchUi.BehaviorDelegate {

    hidden var view;

    function initialize(v) {
        BehaviorDelegate.initialize();
        view = v;
    }

    hidden function cur() {
        return view;
    }

    hidden function saveAndBack() {
        cur().save();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    // A tap on the screen also arrives as "select" (first). Ignore it here, so
    // taps reach onTap (which knows where you tapped) and the button reaches
    // onKey(KEY_ENTER).
    function onSelect() {
        return false;
    }

    function onKey(evt) {
        var k = evt.getKey();
        if (k == WatchUi.KEY_ENTER) {
            return saveAndBack();
        } else if (k == WatchUi.KEY_UP) {
            cur().change(1);
            return true;
        } else if (k == WatchUi.KEY_DOWN) {
            cur().change(-1);
            return true;
        }
        return false;
    }

    function onTap(evt) {
        var w = System.getDeviceSettings().screenWidth;
        var x = evt.getCoordinates()[0];
        if (x < w / 3) {
            cur().change(-1);
        } else if (x > w * 2 / 3) {
            cur().change(1);
        }
        return true;
    }

    function onSwipe(evt) {
        return true;
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
