import Toybox.BluetoothLowEnergy;
import Toybox.Lang;
import Toybox.Time;

class BleManager {
    private var _delegate as CgmBleDelegate;
    private var _state as Number;
    private var _startedAt as Number?;
    private var _retryAt as Number;
    private var _reading as GlucoseReading?;
    // Own non-medical test UUIDs for a self-built test peripheral.
    private var _serviceUuid as BluetoothLowEnergy.Uuid;
    private var _charUuid as BluetoothLowEnergy.Uuid;

    function initialize() {
        _reading = null;
        _serviceUuid = BluetoothLowEnergy.stringToUuid("7a1c0001-5e4d-4b1a-9c3e-2f6d8b0a1c00");
        _charUuid = BluetoothLowEnergy.stringToUuid("7a1c0002-5e4d-4b1a-9c3e-2f6d8b0a1c00");
        _delegate = new CgmBleDelegate();
        _delegate.setManager(self);
        BluetoothLowEnergy.setDelegate(_delegate);
        BluetoothLowEnergy.registerProfile({
            :uuid => _serviceUuid,
            :characteristics => [{
                :uuid => _charUuid,
                :descriptors => [BluetoothLowEnergy.cccdUuid()]
            }]
        });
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
            _state = GlucoseState.A_AGUARDAR_LEITURA;
            subscribe(device);
        } else {
            _state = GlucoseState.DESLIGADO;
            _retryAt = Time.now().value() + 10;
        }
    }

    function getReading() as GlucoseReading? {
        return _reading;
    }

    private function subscribe(device as BluetoothLowEnergy.Device) as Void {
        var service = device.getService(_serviceUuid);
        if (service == null) {
            _state = GlucoseState.ERRO;
            return;
        }
        var characteristic = service.getCharacteristic(_charUuid);
        if (characteristic == null) {
            _state = GlucoseState.ERRO;
            return;
        }
        var cccd = characteristic.getDescriptor(BluetoothLowEnergy.cccdUuid());
        if (cccd != null) {
            cccd.requestWrite([0x01, 0x00]b);
        }
    }

    // Test packet: uint16 LE mg/dL, uint8 trend (0..4), uint16 LE age in seconds.
    static function parsePacket(value as ByteArray, now as Number) as GlucoseReading? {
        if (value.size() < 5) {
            return null;
        }
        var mgdl = value[0] | (value[1] << 8);
        var trendCode = value[2];
        var age = value[3] | (value[4] << 8);
        var trends = ["falling_fast", "falling", "stable", "rising", "rising_fast"];
        if (trendCode > 4) {
            return null;
        }
        var reading = new GlucoseReading(mgdl.toFloat(), trends[trendCode], now - age, now, "ble-test");
        return reading.validate(now) ? reading : null;
    }

    function onCharacteristicChanged(characteristic as BluetoothLowEnergy.Characteristic, value as ByteArray) as Void {
        var parsed = parsePacket(value, Time.now().value());
        if (parsed != null) {
            _reading = parsed;
            _state = GlucoseState.LIGADO;
        }
    }

    function onCharacteristicRead(characteristic as BluetoothLowEnergy.Characteristic, status as BluetoothLowEnergy.Status, value as ByteArray?) as Void {}

    function onProfileRegister(uuid as BluetoothLowEnergy.Uuid, status as BluetoothLowEnergy.Status) as Void {
        if (status != BluetoothLowEnergy.STATUS_SUCCESS) {
            _state = GlucoseState.ERRO;
        }
    }
    function onEncryptionStatus(device as BluetoothLowEnergy.Device, status as BluetoothLowEnergy.Status) as Void {}
}
