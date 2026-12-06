using Toybox.Application.Properties;
using Toybox.Application.Storage;
using Toybox.Lang;

// Values the user sets in the Garmin Connect phone app (Connect IQ app settings).
module Settings {

    function get(key, fallback) {
        var v = null;
        try {
            v = Properties.getValue(key);
        } catch (e) {
            v = null;
        }
        return v == null ? fallback : v;
    }

    function name() {
        var n = get("name", "").toString();
        return n.length() == 0 ? "Me" : n;
    }

    // Club server, e.g. https://example.org/api
    function server() {
        var s = get("server", "").toString();
        while (s.length() > 0 && s.substring(s.length() - 1, s.length()).equals("/")) {
            s = s.substring(0, s.length() - 1);
        }
        return s;
    }

    // This watch's own key, from: sudo icebath key <person> watch
    function keyId() {
        return get("keyId", "").toString();
    }

    function keySecret() {
        return get("keySecret", "").toString();
    }

    // Walk-to-water and time-in-water are chosen on the watch (stored values
    // win), else the properties default, else 0:15 / 5:00.
    function stored(key, fallback) {
        var v = Storage.getValue(key);
        if (v == null || !(v instanceof Lang.Number)) {
            v = get(key, fallback);
        }
        return v;
    }

    function prepSec() {
        return stored("prepSec", 15);
    }

    function targetSec() {
        return stored("targetSec", 300);
    }

    function recoverySec() {
        return stored("recoverySec", 120);
    }

    function setRecoverySec(v) {
        Storage.setValue("recoverySec", v);
    }

    function setPrepSec(v) {
        Storage.setValue("prepSec", v);
    }

    function setTargetSec(v) {
        Storage.setValue("targetSec", v);
    }

    function recordActivity() {
        return get("recordActivity", true);
    }
}
