import Toybox.Application;
import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.WatchUi;

class CgmApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new CgmDataField()];
    }

    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        return [new CgmSettingsView(), new CgmSettingsDelegate()];
    }
}
