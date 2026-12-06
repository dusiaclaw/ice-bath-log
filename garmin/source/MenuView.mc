using Toybox.Graphics;
using Toybox.WatchUi;

// Start screen: "New dip" / "Settings". Root of the view stack: every other
// screen is pushed on top of it and popped to come back.
class MenuView extends WatchUi.View {

    var sel = 0;

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        Ui.clear(dc);
        var cx = w / 2;
        Ui.text(dc, cx, h * 0.13, Graphics.FONT_SMALL, Ui.ICE, "ICE BATH");
        var names = ["New dip", "Settings"];
        for (var i = 0; i < 2; i++) {
            Ui.drawRow(dc, w, h, i, sel == i);
            Ui.text(dc, cx, Ui.rowCenter(h, i), Graphics.FONT_MEDIUM,
                sel == i ? Graphics.COLOR_WHITE : Ui.DIM, names[i]);
        }
        Ui.text(dc, cx, h * 0.87, Graphics.FONT_TINY, Ui.DIM, Ui.queueLine());
    }
}

class MenuDelegate extends WatchUi.BehaviorDelegate {

    hidden var view;

    function initialize(v) {
        BehaviorDelegate.initialize();
        view = v;
    }

    hidden function open(i) {
        if (i == 0) {
            WatchUi.pushView(new IceBathView(), new IceBathDelegate(), WatchUi.SLIDE_LEFT);
        } else {
            var s = new SettingsView();
            WatchUi.pushView(s, new SettingsDelegate(s), WatchUi.SLIDE_LEFT);
        }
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
            return open(view.sel);
        } else if (k == WatchUi.KEY_DOWN) {
            view.sel = 1;
            WatchUi.requestUpdate();
            return true;
        } else if (k == WatchUi.KEY_UP) {
            view.sel = 0;
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function onTap(evt) {
        var i = Ui.rowAt(evt.getCoordinates()[1], System.getDeviceSettings().screenHeight);
        if (i >= 0) {
            view.sel = i;
            return open(i);
        }
        return true;
    }

    function onSwipe(evt) {
        return true;
    }

    // BACK: leave the app
    function onBack() {
        return false;
    }

    // Hold MENU: upload waiting dips now.
    function onMenu() {
        gUploader.flush();
        WatchUi.requestUpdate();
        return true;
    }
}
