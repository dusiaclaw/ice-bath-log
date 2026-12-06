using Toybox.Application;
using Toybox.WatchUi;

// Shared singletons (one dip model, one uploader per app run).
var gModel = null;
var gUploader = null;

class IceBathApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
        gUploader = new Uploader();
        gModel = new DipModel();
        gUploader.flush();
    }

    function onStop(state) {
        if (gModel != null) {
            gModel.shutdown();
        }
    }

    function getInitialView() {
        var v = new MenuView();
        return [v, new MenuDelegate(v)];
    }

    function onSettingsChanged() {
        if (gUploader != null) {
            gUploader.flush();
        }
        WatchUi.requestUpdate();
    }
}
