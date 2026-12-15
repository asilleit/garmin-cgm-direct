import Toybox.Lang;

// Placeholder for an explicitly identified and authorized BLE protocol.
// It does not declare UUIDs, parse packets, or claim CGM connectivity.
class BleGlucoseSource {
    private var _state as Number;
    private var _capabilities as SourceCapabilities;

    function initialize() {
        _state = GlucoseState.DESLIGADO;
        _capabilities = new SourceCapabilities(false, false, false, 300);
    }

    function getState() as Number {
        return _state;
    }

    function getReading() as GlucoseReading? {
        return null;
    }

    function getCapabilities() as SourceCapabilities {
        return _capabilities;
    }
}
