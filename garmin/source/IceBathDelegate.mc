using Toybox.WatchUi;

// Buttons only during a dip: wet fingers and water on a touchscreen make
// taps and swipes unreliable, so those are ignored until the dip is over.
class IceBathDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    // A tap on the screen also arrives as "select" (first). Ignore it here, so
    // taps reach onTap (which knows where you tapped) and the button reaches
    // onKey(KEY_ENTER).
    function onSelect() {
        return false;
    }

    // one button step; when the dip ends, move to the result screen
    hidden function step() {
        var r = gModel.primary();
        if (gModel.state == ST_RECOVERY) {
            WatchUi.switchToView(new RecoveryView(), new RecoveryDelegate(), WatchUi.SLIDE_IMMEDIATE);
        } else if (gModel.state == ST_DONE) {
            WatchUi.switchToView(new DoneView(), new DoneDelegate(), WatchUi.SLIDE_IMMEDIATE);
        }
        return r;
    }

    // vivoactive 4: the upper button arrives only as a raw ENTER key, without
    // a "select" behaviour, so it is caught here. On fenix it is START.
    function onKey(evt) {
        if (evt.getKey() == WatchUi.KEY_ENTER) {
            return step();
        }
        return false;
    }

    // BACK (vivoactive 4: lower button; fenix: BACK/LAP)
    function onBack() {
        var st = gModel.state;
        if (st == ST_IDLE) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);   // back to the menu
            return true;
        } else if (st == ST_PREP) {
            gModel.cancelPrep();
        }
        return true;                 // in the water: BACK does nothing
    }

    // Hold MENU on the start screen: upload waiting dips now.
    function onMenu() {
        if (gModel.state == ST_IDLE) {
            gUploader.flush();
            WatchUi.requestUpdate();
        }
        return true;
    }

    function onTap(evt) {
        var st = gModel.state;
        if (st == ST_IDLE) {
            return step();
        }
        return true;
    }

    function onSwipe(evt) {
        return gModel.state != ST_IDLE;
    }
}
