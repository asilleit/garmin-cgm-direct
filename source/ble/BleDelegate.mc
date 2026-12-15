import Toybox.BluetoothLowEnergy;
import Toybox.Lang;

class CgmBleDelegate extends BluetoothLowEnergy.BleDelegate {
    private var _manager as BleManager?;

    function initialize() {
        BleDelegate.initialize();
        _manager = null;
    }

    function setManager(manager as BleManager) as Void {
        _manager = manager;
    }

    function onScanResults(scanResults as Iterator) as Void {
        if (_manager == null) {
            return;
        }
        for (var result = scanResults.next(); result != null; result = scanResults.next()) {
            if (result instanceof BluetoothLowEnergy.ScanResult) {
                _manager.onScanResult(result);
            }
        }
    }

    function onScanStateChange(scanState as BluetoothLowEnergy.ScanState, status as BluetoothLowEnergy.Status) as Void {
        if (_manager != null) {
            _manager.onScanStateChange(scanState, status);
        }
    }

    function onConnectedStateChanged(device as BluetoothLowEnergy.Device, state as BluetoothLowEnergy.ConnectionState) as Void {
        if (_manager != null) {
            _manager.onConnectedStateChanged(device, state);
        }
    }

    function onCharacteristicChanged(characteristic as BluetoothLowEnergy.Characteristic, value as ByteArray) as Void {
        if (_manager != null) {
            _manager.onCharacteristicChanged(characteristic, value);
        }
    }

    function onCharacteristicRead(characteristic as BluetoothLowEnergy.Characteristic, status as BluetoothLowEnergy.Status, value as ByteArray?) as Void {
        if (_manager != null) {
            _manager.onCharacteristicRead(characteristic, status, value);
        }
    }

    function onProfileRegister(uuid as BluetoothLowEnergy.Uuid, status as BluetoothLowEnergy.Status) as Void {
        if (_manager != null) {
            _manager.onProfileRegister(uuid, status);
        }
    }

    function onEncryptionStatus(device as BluetoothLowEnergy.Device, status as BluetoothLowEnergy.Status) as Void {
        if (_manager != null) {
            _manager.onEncryptionStatus(device, status);
        }
    }
}
