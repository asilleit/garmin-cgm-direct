import Toybox.BluetoothLowEnergy;
import Toybox.Lang;
import Toybox.Time;

class BleManager {
    private var _delegate as CgmBleDelegate;
    private var _state as Number;
    private var _startedAt as Number?;
    private var _retryAt as Number;
    private var _reading as GlucoseReading?;
    private var _lastOffset as Number?;
    private var _enabled as Boolean;
    private var _device as BluetoothLowEnergy.Device?;
    // Standard Bluetooth SIG Continuous Glucose Monitoring Service and Measurement.
    private var _serviceUuid as BluetoothLowEnergy.Uuid;
    private var _charUuid as BluetoothLowEnergy.Uuid;

    function initialize() {
        _reading = null;
        _lastOffset = null;
        _enabled = false;
        _device = null;
        _serviceUuid = BluetoothLowEnergy.longToUuid(0x0000181F00001000l, 0x800000805F9B34FBl);
        _charUuid = BluetoothLowEnergy.longToUuid(0x00002AA700001000l, 0x800000805F9B34FBl);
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
        _enabled = true;
        var now = Time.now().value();
        if (now < _retryAt) {
            return;
        }
        if (_state == GlucoseState.LIGADO || _state == GlucoseState.A_LIGAR
                || _state == GlucoseState.A_AGUARDAR_LEITURA
                || _state == GlucoseState.A_PROCURAR_SENSOR) {
            return;
        }
        _state = GlucoseState.A_PROCURAR_SENSOR;
        BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_SCANNING);
        if (_startedAt == null) {
            _startedAt = now;
        }
    }

    function stop() as Void {
        if (!_enabled) {
            return;
        }
        _enabled = false;
        BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_OFF);
        var device = _device;
        _device = null;
        if (device != null) {
            BluetoothLowEnergy.unpairDevice(device);
        }
        _reading = null;
        _lastOffset = null;
        _retryAt = Time.now().value();
        _state = GlucoseState.DESLIGADO;
        _startedAt = null;
    }

    function getState() as Number {
        return _state;
    }

    function onScanResult(result as BluetoothLowEnergy.ScanResult) as Void {
        if (!_enabled || _state != GlucoseState.A_PROCURAR_SENSOR) {
            return;
        }
        var name = result.getDeviceName();
        if (name != null && name.find("CGMTEST") == 0) {
            BluetoothLowEnergy.setScanState(BluetoothLowEnergy.SCAN_STATE_OFF);
            _state = GlucoseState.A_LIGAR;
            _device = BluetoothLowEnergy.pairDevice(result);
            if (_device == null) {
                _state = GlucoseState.ERRO;
                _retryAt = Time.now().value() + 10;
            }
        }
    }

    function onScanStateChange(scanState as BluetoothLowEnergy.ScanState, status as BluetoothLowEnergy.Status) as Void {
        if (!_enabled) {
            return;
        }
        if (status != BluetoothLowEnergy.STATUS_SUCCESS) {
            _state = GlucoseState.ERRO;
            _retryAt = Time.now().value() + 10;
            return;
        }
        if (scanState == BluetoothLowEnergy.SCAN_STATE_OFF) {
            var now = Time.now().value();
            if (_state == GlucoseState.A_PROCURAR_SENSOR) {
                _state = GlucoseState.DESLIGADO;
                _retryAt = now + 5;
            }
        }
    }

    function onConnectedStateChanged(device as BluetoothLowEnergy.Device, state as BluetoothLowEnergy.ConnectionState) as Void {
        if (!_enabled) {
            return;
        }
        if (state == BluetoothLowEnergy.CONNECTION_STATE_CONNECTED) {
            _device = device;
            _state = GlucoseState.A_AGUARDAR_LEITURA;
            subscribe(device);
        } else {
            _device = null;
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
        } else {
            _state = GlucoseState.ERRO;
        }
    }

    // IEEE-11073 16-bit SFLOAT (12-bit signed mantissa, 4-bit signed exponent).
    // Returns null for NaN, NRes, +/-INFINITY and reserved values.
    static function sfloat(low as Number, high as Number) as Float? {
        var raw = low | (high << 8);
        var mantissa = raw & 0x0FFF;
        var exponent = (raw >> 12) & 0x0F;
        if (mantissa >= 0x07FE && mantissa <= 0x0802) {
            return null;
        }
        if (mantissa >= 0x0800) {
            mantissa -= 0x1000;
        }
        if (exponent >= 0x08) {
            exponent -= 0x10;
        }
        var result = mantissa.toFloat();
        while (exponent > 0) {
            result *= 10.0f;
            exponent--;
        }
        while (exponent < 0) {
            result /= 10.0f;
            exponent++;
        }
        return result;
    }

    static function trendFromRate(rate as Float) as String {
        if (rate >= 2.0f) { return "rising_fast"; }
        if (rate >= 1.0f) { return "rising"; }
        if (rate > -1.0f) { return "stable"; }
        if (rate > -2.0f) { return "falling"; }
        return "falling_fast";
    }

    // Bluetooth CGM Measurement (0x2AA7): [size, flags, glucose SFLOAT mg/dL,
    // time offset uint16 min, optional annunciation octets, trend SFLOAT, quality SFLOAT].
    // Returns the newest valid record of the notification or null.
    function parsePacket(value as ByteArray, now as Number) as GlucoseReading? {
        var best = null;
        var pos = 0;
        while (pos + 6 <= value.size()) {
            var size = value[pos];
            if (size < 6 || pos + size > value.size()) {
                break;
            }
            var flags = value[pos + 1];
            var glucose = sfloat(value[pos + 2], value[pos + 3]);
            var offset = value[pos + 4] | (value[pos + 5] << 8);
            var idx = pos + 6;
            var trend = "unknown";
            if ((flags & 0x01) != 0 && idx + 2 <= pos + size) {
                var rate = sfloat(value[idx], value[idx + 1]);
                if (rate != null) {
                    trend = trendFromRate(rate);
                }
            }
            if (glucose != null) {
                if (_lastOffset != null && _lastOffset == offset && _reading != null) {
                    best = _reading;
                } else {
                    var candidate = new GlucoseReading(glucose, trend, now, now, "ble-cgm");
                    if (candidate.validate(now)) {
                        best = candidate;
                        _lastOffset = offset;
                    }
                }
            }
            pos += size;
        }
        return best;
    }

    function onCharacteristicChanged(characteristic as BluetoothLowEnergy.Characteristic, value as ByteArray) as Void {
        if (!_enabled) {
            return;
        }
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
