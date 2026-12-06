using Toybox.Application.Storage;

// Dips waiting to be uploaded. Each dip is stored under its own key so no
// single stored value grows large; "ids" keeps the order.
module Queue {

    const MAX = 40;

    function ids() {
        var q = Storage.getValue("ids");
        return q == null ? [] : q;
    }

    function size() {
        return ids().size();
    }

    function add(row) {
        var id = row["dipId"];
        var q = ids();
        q.add(id);
        while (q.size() > MAX) {
            Storage.deleteValue("dip_" + q[0]);
            q = q.slice(1, null);
        }
        Storage.setValue("dip_" + id, row);
        Storage.setValue("ids", q);
    }

    function get(id) {
        return Storage.getValue("dip_" + id);
    }

    // A dip the server refused goes to the back so it cannot block the others.
    function moveToBack(id) {
        var q = ids();
        if (q.size() > 1 && q.remove(id)) {
            q.add(id);
            Storage.setValue("ids", q);
        }
    }

    function remove(id) {
        var q = ids();
        q.remove(id);
        Storage.setValue("ids", q);
        Storage.deleteValue("dip_" + id);
    }
}
