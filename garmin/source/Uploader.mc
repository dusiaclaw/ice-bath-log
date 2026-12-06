using Toybox.Communications;
using Toybox.Cryptography;
using Toybox.Lang;
using Toybox.StringUtil;
using Toybox.Time;
using Toybox.WatchUi;

// Sends queued dips, one per request, to the club server (icebath API).
// The watch has no internet of its own: requests go through the Garmin
// Connect app on the paired phone, so a dip recorded away from the phone
// simply waits in the queue until the next time it is in reach.
//
// Every request is signed with this watch's own key (HMAC-SHA256), see the
// server's docs for the scheme. The server ignores dips it already has, so a
// retry never duplicates.
class Uploader {

    var busy = false;
    var sendingId = null;
    var status = "";

    function initialize() {
    }

    function flush() {
        if (busy) {
            return;
        }
        var q = Queue.ids();
        if (q.size() == 0) {
            status = "";
            return;
        }
        var server = Settings.server();
        if (server.length() == 0 || Settings.keyId().length() == 0 || Settings.keySecret().length() != 64) {
            status = "No club key set";
            return;
        }
        var row = Queue.get(q[0]);
        if (row == null) {
            Queue.remove(q[0]);
            flush();
            return;
        }
        var url = server + "/dips";
        // base64, because Garmin's request encoder does not escape quotes
        // inside string values; the signature covers this exact text
        var payload = StringUtil.convertEncodedString(Json.encode({ "rows" => [row] }), {
            :fromRepresentation => StringUtil.REPRESENTATION_STRING_PLAIN_TEXT,
            :toRepresentation => StringUtil.REPRESENTATION_STRING_BASE64
        });
        var t = Time.now().value().toString();
        var sig = sign("POST", pathOf(url), t, payload);
        if (sig == null) {
            status = "Bad club key";
            return;
        }
        busy = true;
        sendingId = q[0];
        status = "Uploading...";
        Communications.makeWebRequest(
            url,
            { "p" => payload },
            {
                :method => Communications.HTTP_REQUEST_METHOD_POST,
                :headers => {
                    "Content-Type" => Communications.REQUEST_CONTENT_TYPE_JSON,
                    "X-Ice-Key" => Settings.keyId(),
                    "X-Ice-Time" => t,
                    "X-Ice-Sig" => sig
                },
                :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
            },
            method(:onResponse)
        );
        WatchUi.requestUpdate();
    }

    function onResponse(code as Lang.Number, data as Lang.Dictionary or Lang.String or Lang.ByteArray or Null) as Void {
        busy = false;
        var ok = code == 200 && data instanceof Lang.Dictionary && data["ok"] == true;
        if (ok) {
            Queue.remove(sendingId);
            sendingId = null;
            status = "Uploaded";
            flush();
        } else {
            if (code == Communications.BLE_CONNECTION_UNAVAILABLE) {
                status = "Phone not in reach - will retry";
            } else if (code == 401) {
                status = "Club key refused";
            } else {
                status = "Upload error " + code;
            }
            if (code >= 400 && code != 401) {
                Queue.moveToBack(sendingId);   // server refused this dip: try the next one next time
            }
        }
        WatchUi.requestUpdate();
    }

    // "https://host/api/dips" -> "/api/dips"
    hidden function pathOf(url) {
        var i = url.find("://");
        var rest = i == null ? url : url.substring(i + 3, url.length());
        var j = rest.find("/");
        return j == null ? "/" : rest.substring(j, rest.length());
    }

    // hex(HMAC-SHA256(secret, METHOD \n PATH \n TIME \n PAYLOAD))
    hidden function sign(method, path, t, payload) {
        try {
            var key = StringUtil.convertEncodedString(Settings.keySecret(), {
                :fromRepresentation => StringUtil.REPRESENTATION_STRING_HEX,
                :toRepresentation => StringUtil.REPRESENTATION_BYTE_ARRAY
            });
            var mac = new Cryptography.HashBasedMessageAuthenticationCode({
                :algorithm => Cryptography.HASH_SHA256,
                :key => key
            });
            mac.update(StringUtil.convertEncodedString(method + "\n" + path + "\n" + t + "\n" + payload, {
                :fromRepresentation => StringUtil.REPRESENTATION_STRING_PLAIN_TEXT,
                :toRepresentation => StringUtil.REPRESENTATION_BYTE_ARRAY
            }));
            return StringUtil.convertEncodedString(mac.digest(), {
                :fromRepresentation => StringUtil.REPRESENTATION_BYTE_ARRAY,
                :toRepresentation => StringUtil.REPRESENTATION_STRING_HEX
            }).toLower();
        } catch (e) {
            return null;
        }
    }
}
