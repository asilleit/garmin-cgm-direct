import Toybox.Activity;
import Toybox.Application.Storage;
import Toybox.FitContributor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

class CgmDataField extends WatchUi.DataField {
    private var _mock as MockGlucoseSource;
    private var _reading as GlucoseReading?;
    private var _fitField as FitContributor.Field?;
    private var _history as GlucoseHistory;
    private var _ble as BleGlucoseSource;
    private var _bleState as Number;
    private var _lastReading as GlucoseReading?;
    private var _readingTimerSec as Number?;

    function initialize() {
        DataField.initialize();
        _lastReading = null;
        _readingTimerSec = null;
        _mock = new MockGlucoseSource();
        _reading = null;
        _history = new GlucoseHistory(24);
        _fitField = null;
        _ble = new BleGlucoseSource();
        _bleState = GlucoseState.DESLIGADO;
    }

    function compute(info as Info) as Void {
        var bleTest = Storage.getValue("ble_test_enabled") as Boolean?;
        if (bleTest != null && bleTest) {
            _ble.start();
            _bleState = _ble.getState();
            _reading = _ble.getReading();
        } else {
            _ble.stop();
            _bleState = GlucoseState.DESLIGADO;
            _reading = _mock.getReading();
        }
        var current = _reading;
        if (current != null) {
            _history.add(current);
            // Activity elapsed time when a new BLE reading arrived.
            if (current != _lastReading && "ble-cgm".equals(current.source)) {
                var timer = info.timerTime;
                _readingTimerSec = timer != null ? timer / 1000 : null;
            }
        }
        _lastReading = _reading;
        recordFitReading();
    }

    function onShow() as Void {
        // The BLE source is connected by a future authorized adapter.
        // The demo source remains the only source in this build.
    }

    function onHide() as Void {
        // A real source must stop scans and release BLE resources here.
    }

    function onUpdate(dc as Dc) as Void {
        var width = dc.getWidth();
        var height = dc.getHeight();

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var now = Time.now().value();
        var valid = false;
        var valueText = "--";
        var ageText = "";
        var trendText = "--";
        var stateText = "SEM DADOS";
        var stateColor = Graphics.COLOR_LT_GRAY;

        var reading = _reading;
        if (reading != null) {
            valid = reading.validate(now);
            if (valid) {
                var measuredAt = reading.measuredAt;
                if (measuredAt == null) {
                    measuredAt = now;
                }
                var age = now - measuredAt;
                if (age < 0) {
                    age = 0;
                }
                if (age > 900) {
                    stateText = "DADOS ANTIGOS";
                    stateColor = Graphics.COLOR_YELLOW;
                    valueText = "--";
                    trendText = "--";
                    ageText = "há " + formatAge(age);
                } else {
                    stateText = "ble-cgm".equals(reading.source) ? "LIGADO" : "DEMO / LIGADO";
                    stateColor = Graphics.COLOR_GREEN;
                    var useMmol = Storage.getValue("unit_mmol") as Boolean?;
                    if (useMmol != null && useMmol) {
                        valueText = formatMmol(reading.valueMgdl) + " mmol/L";
                    } else {
                        valueText = formatMgdl(reading.valueMgdl) + " mg/dL";
                    }
                    trendText = GlucoseReading.trendSymbol(reading.trend);
                    ageText = "há " + formatAge(age);
                    var timerSec = _readingTimerSec;
                    if (timerSec != null) {
                        ageText += " @" + (timerSec / 60) + ":" + (timerSec % 60).format("%02d");
                    }
                }
            }
        }

        if (!valid) {
            valueText = "--";
            ageText = "SEM LEITURA";
            trendText = "--";
            var bleTest = Storage.getValue("ble_test_enabled") as Boolean?;
            if (bleTest != null && bleTest) {
                stateText = GlucoseState.label(_bleState);
                stateColor = _bleState == GlucoseState.LIGADO
                    ? Graphics.COLOR_YELLOW
                    : Graphics.COLOR_LT_GRAY;
            } else {
                stateText = "SEM DADOS";
                stateColor = Graphics.COLOR_LT_GRAY;
            }
        }

        var compact = height < 70;
        dc.setColor(stateColor, Graphics.COLOR_BLACK);
        dc.drawText(width / 2, compact ? 2 : height / 8, Graphics.FONT_XTINY,
            stateText, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(width / 2, compact ? height / 2 - 15 : height / 2 - 23,
            compact ? Graphics.FONT_MEDIUM : Graphics.FONT_LARGE,
            valueText, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawText(width / 2, height - (compact ? 17 : height / 7),
            Graphics.FONT_XTINY,
            trendText + "  " + ageText,
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    static function formatMgdl(value as Float) as String {
        var rounded = (value + 0.5).toNumber();
        return rounded.toString();
    }

    static function formatMmol(value as Float) as String {
        var mmol = value / 18.0182f;
        var tenths = (mmol * 10.0f + 0.5f).toNumber();
        var whole = (tenths / 10).toNumber();
        var decimal = tenths - (whole * 10);
        return whole.toString() + "." + decimal.toString();
    }

    static function formatAge(seconds as Number) as String {
        if (seconds < 60) {
            return seconds.toString() + " s";
        }
        var minutes = (seconds / 60).toNumber();
        if (minutes < 60) {
            return minutes.toString() + " min";
        }
        var hours = (minutes / 60).toNumber();
        return hours.toString() + " h";
    }

    private function recordFitReading() as Void {
        var enabled = Storage.getValue("record_fit") as Boolean?;
        if (enabled == null || !enabled) {
            return;
        }
        var reading = _reading;
        if (reading == null || !reading.isValid || !"ble".equals(reading.source)) {
            return;
        }
        if (_fitField == null) {
            _fitField = createField(
                "glucose_mgdl",
                1001,
                FitContributor.DATA_TYPE_FLOAT,
                {:mesgType => FitContributor.MESG_TYPE_RECORD, :units => "mg/dL"}
            );
        }
        _fitField.setData(reading.valueMgdl);
    }
}
