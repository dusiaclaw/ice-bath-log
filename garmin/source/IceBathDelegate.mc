using Toybox.WatchUi;

// Buttons only during a dip: wet fingers and water on a touchscreen make
// taps and swipes unreliable, so those are ignored until the dip is over.
class IceBathDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    // START (vivoactive 4: upper button; fenix: START/STOP)
    function onSelect() {
        return gModel.primary();
    }

    // BACK (vivoactive 4: lower button; fenix: BACK/LAP)
    function onBack() {
        var st = gModel.state;
        if (st == ST_IDLE) {
            return false;            // leave the app
        } else if (st == ST_PREP) {
            gModel.cancelPrep();
        } else if (st == ST_DONE) {
            WatchUi.pushView(
                new WatchUi.Confirmation("Discard this dip?"),
                new DiscardDelegate(),
                WatchUi.SLIDE_IMMEDIATE);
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
            return gModel.primary();
        }
        return true;
    }

    function onSwipe(evt) {
        return gModel.state != ST_IDLE;
    }
}

class DiscardDelegate extends WatchUi.ConfirmationDelegate {

    function initialize() {
        ConfirmationDelegate.initialize();
    }

    function onResponse(response) {
        if (response == WatchUi.CONFIRM_YES) {
            gModel.discard();
        }
        return true;
    }
}
