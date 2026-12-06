using Toybox.Graphics;

// Small drawing helpers shared by the screens.
module Ui {

    const ICE = Graphics.COLOR_BLUE;
    const HR = Graphics.COLOR_RED;
    const DIM = Graphics.COLOR_LT_GRAY;

    function clock(sec) {
        if (sec < 0) { sec = 0; }
        return (sec / 60) + ":" + (sec % 60).format("%02d");
    }

    function text(dc, x, y, font, colour, s) {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, s, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function clear(dc) {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
    }

    // Two big rows (menu and settings): which one is at y? -1 = none.
    function rowAt(y, h) {
        var f = y.toFloat() / h;
        if (f >= 0.22 && f < 0.5) { return 0; }
        if (f >= 0.5 && f < 0.78) { return 1; }
        return -1;
    }

    // outline of row i (0/1), highlighted when selected
    function drawRow(dc, w, h, i, selected) {
        var y = (h * (0.25 + 0.27 * i)).toNumber();
        var rh = (h * 0.23).toNumber();
        var x = (w * 0.12).toNumber();
        dc.setColor(selected ? ICE : Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(selected ? 4 : 2);
        dc.drawRoundedRectangle(x, y, w - 2 * x, rh, 12);
        dc.setPenWidth(1);
    }

    function rowCenter(h, i) {
        return (h * (0.365 + 0.27 * i)).toNumber();
    }

    // Three rows (settings): which one is at y? -1 = none.
    function rowAt3(y, h) {
        var f = y.toFloat() / h;
        if (f < 0.17 || f >= 0.87) { return -1; }
        var i = ((f - 0.17) / 0.23).toNumber();
        return i > 2 ? 2 : i;
    }

    function drawRow3(dc, w, h, i, selected) {
        var y = (h * (0.19 + 0.23 * i)).toNumber();
        var rh = (h * 0.20).toNumber();
        var x = (w * 0.16).toNumber();
        dc.setColor(selected ? ICE : Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(selected ? 4 : 2);
        dc.drawRoundedRectangle(x, y, w - 2 * x, rh, 10);
        dc.setPenWidth(1);
    }

    function rowCenter3(h, i) {
        return (h * (0.29 + 0.23 * i)).toNumber();
    }

    function inQueue(id) {
        return id != null && Queue.ids().indexOf(id) >= 0;
    }

    function queueLine() {
        var q = Queue.size();
        var st = gUploader != null ? gUploader.status : "";
        var msg = st;
        if (q > 0) {
            msg = q.toString() + (q == 1 ? " dip" : " dips") + " to upload";
            if (st.length() > 0 && !st.equals("Uploaded")) {
                msg = msg + "\n" + st;
            }
        }
        return msg;
    }
}
