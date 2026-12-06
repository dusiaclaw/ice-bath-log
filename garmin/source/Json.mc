using Toybox.Lang;

// Minimal JSON encoder. The upload is signed over the exact JSON text, so the
// watch builds that text itself instead of letting the phone serialise it.
module Json {

    function encode(v) {
        if (v == null) {
            return "null";
        }
        if (v instanceof Lang.String) {
            return quote(v);
        }
        if (v instanceof Lang.Boolean) {
            return v ? "true" : "false";
        }
        if (v instanceof Lang.Number || v instanceof Lang.Long) {
            return v.toString();
        }
        if (v instanceof Lang.Float || v instanceof Lang.Double) {
            return v.format("%.3f");
        }
        if (v instanceof Lang.Array) {
            var s = "[";
            for (var i = 0; i < v.size(); i++) {
                s += (i > 0 ? "," : "") + encode(v[i]);
            }
            return s + "]";
        }
        if (v instanceof Lang.Dictionary) {
            var ks = v.keys();
            var s = "{";
            for (var i = 0; i < ks.size(); i++) {
                s += (i > 0 ? "," : "") + quote(ks[i].toString()) + ":" + encode(v[ks[i]]);
            }
            return s + "}";
        }
        return quote(v.toString());
    }

    function quote(s) {
        var cs = s.toCharArray();
        var out = "\"";
        for (var i = 0; i < cs.size(); i++) {
            var c = cs[i];
            var n = c.toNumber();
            if (c == '"') {
                out += "\\\"";
            } else if (c == '\\') {
                out += "\\\\";
            } else if (n < 32) {
                out += "\\u" + n.format("%04x");
            } else {
                out += c.toString();
            }
        }
        return out + "\"";
    }
}
