import Toybox.BluetoothLowEnergy;
import Toybox.Lang;
import Toybox.Time;

class BleManager {
    private var _delegate as CgmBleDelegate;
    private var _state as Number;
    private var _startedAt as Number?;
    private var _retryAt as Number;

    function initialize() {
        _delegate = new CgmBleDelegate();
        _delegate.setManager(self);
        BluetoothLowEnergy.setDelegate(_delegate);
        _state = GlucoseState.DESLIGADO;
        _startedAt = null;
        _retryAt = 0;
    }

    function start() as Void {
        var now = Time.now().value();
        if (now < _retryAt) {
            return;
        }
        if (_state == GlucoseState.LIGADO || _state == GlucoseState.A_LIGAR) {
            return;
        }
        _state = GlucoseState.A_PROCURAR_SENSOR;
        BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_SCANNING);
        if (_startedAt == null) {
            _startedAt = now;
        }
    }

    function stop() as Void {
        BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_OFF);
        _retryAt = Time.now().value();
        _state = GlucoseState.DESLIGADO;
        _startedAt = null;
    }

    function getState() as Number {
        return _state;
    }

    function onScanResult(result as BluetoothLowEnergy.ScanResult) as Void {
        var name = result.getDeviceName();
        if (name != null && name.find("CGMTEST") == 0) {
            BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_OFF);
            _state = GlucoseState.A_LIGAR;
            BluetoothLowEnergy.pairDevice(result);
        }
    }

    function onScanStateChange(scanState as BluetoothLowEnergy.ScanState, status as BluetoothLowEnergy.Status) as Void {
        if (scanState == BluetoothLowEnergy.SCAN_STATE_OFF) {
            var now = Time.now().value();
            if (_state == GlucoseState.A_PROCURAR_SENSOR) {
                _retryAt = now + 5;
            }
        }
    }

    function onConnectedStateChanged(device as BluetoothLowEnergy.Device, state as BluetoothLowEnergy.ConnectionState) as Void {
        if (state == BluetoothLowEnergy.CONNECTION_STATE_CONNECTED) {
            _state = GlucoseState.LIGADO;
        } else {
            _state = GlucoseState.DESLIGADO;
            _retryAt = Time.now().value() + 10;
        }
    }

    function onCharacteristicChanged(characteristic as BluetoothLowEnergy.Characteristic, value as ByteArray) as Void {}
    function onCharacteristicRead(characteristic as BluetoothLowEnergy.Characteristic, status as BluetoothLowEnergy.Status, value as ByteArray?) as Void {}
    function onProfileRegister(uuid as BluetoothLowEnergy.Uuid, status as BluetoothLowEnergy.Status) as Void {}
    function onEncryptionStatus(device as BluetoothLowEnergy.Device, status as BluetoothLowEnergy.Status) as Void {}
}
