import Toybox.Application.Storage;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class CgmSettingsView extends WatchUi.View {
    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, dc.getHeight() / 2 - 12,
            Graphics.FONT_SMALL, "Pressione MENU\npara definir a unidade",
            (Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER));
    }
}

class CgmSettingsDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onMenu() as Boolean {
        var menu = new WatchUi.Menu();
        menu.setTitle("CGM Direct");
        var mmol = Storage.getValue("unit_mmol") as Boolean?;
        var useMmol = (mmol != null && mmol);
        var unitLabel = useMmol ? "Unidade: mmol/L" : "Unidade: mg/dL";
        menu.addItem(unitLabel, :unit_mmol);
        menu.addItem("Gravar no FIT: desligado", :record_fit_disabled);
        var bleTest = Storage.getValue("ble_test_enabled") as Boolean?;
        var bleEnabled = (bleTest != null && bleTest);
        menu.addItem(bleEnabled ? "BLE teste: ligado" : "BLE teste: desligado", :ble_test_enabled);
        WatchUi.pushView(menu, new CgmSettingsMenuDelegate(), WatchUi.SLIDE_IMMEDIATE);
        return true;
    }
}

class CgmSettingsMenuDelegate extends WatchUi.MenuInputDelegate {
    function initialize() {
        MenuInputDelegate.initialize();
    }

    function onMenuItem(item as Symbol) as Void {
        if (item == :unit_mmol) {
            var current = Storage.getValue("unit_mmol") as Boolean?;
            var useMmol = (current != null && current);
            Storage.setValue("unit_mmol", !useMmol);
        } else if (item == :record_fit_disabled) {
            // Intentionally no-op: FIT recording requires a validated real BLE
            // adapter and explicit privacy/regulatory acceptance.
        } else if (item == :ble_test_enabled) {
            var current = Storage.getValue("ble_test_enabled") as Boolean?;
            var enabled = (current != null && current);
            Storage.setValue("ble_test_enabled", !enabled);
        }
    }
}
