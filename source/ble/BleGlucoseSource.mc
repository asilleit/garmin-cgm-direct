import Toybox.Lang;

// Placeholder for an explicitly identified and authorized BLE protocol.
// It does not declare UUIDs, parse packets, or claim CGM connectivity.
class BleGlucoseSource {
    private var _state as Number;
    private var _capabilities as SourceCapabilities;
    private var _manager as BleManager;

    function initialize() {
        _state = GlucoseState.DESLIGADO;
        _capabilities = new SourceCapabilities(false, false, false, 300);
        _manager = new BleManager();
    }

    function getState() as Number {
        _state = _manager.getState();
        return _state;
    }

    function getReading() as GlucoseReading? {
        return _manager.getReading();
    }

    function getCapabilities() as SourceCapabilities {
        return _capabilities;
    }

    function start() as Void {
        _manager.start();
    }

    function stop() as Void {
        _manager.stop();
    }
}
