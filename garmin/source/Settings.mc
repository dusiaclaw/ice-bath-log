using Toybox.Application.Properties;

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

    function prepSec() {
        return get("prepSec", 60);
    }

    function targetSec() {
        return get("targetSec", 180);
    }

    function recordActivity() {
        return get("recordActivity", true);
    }
}
