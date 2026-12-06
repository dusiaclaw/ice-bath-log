using Toybox.Graphics;
using Toybox.System;
using Toybox.Timer;
using Toybox.WatchUi;

enum {
    UP_WAIT,    // uploading
    UP_OK,      // uploaded
    UP_LATER    // still queued, goes out when the phone is near
}

// After SAVE: follows the upload of the saved dip, then returns to the menu.
class UploadView extends WatchUi.View {

    hidden var id;
    hidden var phase = UP_WAIT;
    hidden var t0;
    hidden var tPhase;
    hidden var timer;
    hidden var closed = false;

    function initialize(dipId) {
        View.initialize();
        id = dipId;
        t0 = System.getTimer();
        tPhase = t0;
        timer = new Timer.Timer();
        timer.start(method(:onTick), 400, true);
        if (gUploader != null) {
            gUploader.flush();
        }
    }

    function onTick() as Void {
        if (closed) {
            return;
        }
        var now = System.getTimer();
        if (phase == UP_WAIT) {
            if (!Ui.inQueue(id)) {
                phase = UP_OK;
                tPhase = now;
            } else {
                var el = now - t0;
                // nothing in flight any more (no key, no phone, error): do not wait for 10 s
                var stuck = !gUploader.busy && el > 1500;
                if (el > 10000 || stuck) {
                    phase = UP_LATER;
                    tPhase = now;
                }
            }
        } else if (now - tPhase >= (phase == UP_OK ? 2000 : 3000)) {
            close();
            return;
        }
        WatchUi.requestUpdate();
    }

    function close() {
        if (closed) {
            return;
        }
        closed = true;
        timer.stop();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        Ui.clear(dc);
        var cx = w / 2;
        if (phase == UP_WAIT) {
            Ui.text(dc, cx, h * 0.5, Graphics.FONT_MEDIUM, Graphics.COLOR_WHITE, "Uploading...");
        } else if (phase == UP_OK) {
            Ui.text(dc, cx, h * 0.62, Graphics.FONT_MEDIUM, Graphics.COLOR_GREEN, "Uploaded");
            // check mark drawn by hand (no glyph needed)
            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(8);
            var u = (w * 0.07).toNumber();
            var y = (h * 0.36).toNumber();
            dc.drawLine(cx - 2 * u, y, cx - u / 2, y + u * 3 / 2);
            dc.drawLine(cx - u / 2, y + u * 3 / 2, cx + 2 * u, y - u);
            dc.setPenWidth(1);
        } else {
            Ui.text(dc, cx, h * 0.38, Graphics.FONT_MEDIUM, Graphics.COLOR_WHITE, "Saved");
            Ui.text(dc, cx, h * 0.54, Graphics.FONT_SMALL, Ui.DIM, "uploads when");
            Ui.text(dc, cx, h * 0.65, Graphics.FONT_SMALL, Ui.DIM, "your phone is near");
        }
    }
}

class UploadDelegate extends WatchUi.BehaviorDelegate {

    hidden var view;

    function initialize(v) {
        BehaviorDelegate.initialize();
        view = v;
    }

    hidden function leave() {
        view.close();
        return true;
    }

    // A tap on the screen also arrives as "select" (first). Ignore it here, so
    // taps reach onTap (which knows where you tapped) and the button reaches
    // onKey(KEY_ENTER).
    function onSelect() {
        return false;
    }

    function onKey(evt) {
        return leave();
    }

    function onBack() {
        return leave();
    }

    function onTap(evt) {
        return true;
    }

    function onSwipe(evt) {
        return true;
    }
}
