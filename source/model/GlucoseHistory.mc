import Toybox.Lang;

class GlucoseHistory {
    private var _samples as Array<GlucoseReading?>;
    private var _position as Number;
    private var _count as Number;

    function initialize(limit as Number) {
        _samples = new [limit];
        _position = 0;
        _count = 0;
    }

    function add(reading as GlucoseReading) as Void {
        _samples[_position] = reading;
        _position = (_position + 1) % _samples.size();
        if (_count < _samples.size()) {
            _count++;
        }
    }

    function size() as Number {
        return _count;
    }

    function get(index as Number) as GlucoseReading? {
        if (index < 0 || index >= _count) {
            return null;
        }
        var start = (_position - _count + _samples.size()) % _samples.size();
        var position = (start + index) % _samples.size();
        return _samples[position];
    }

    function clear() as Void {
        _samples = new [_samples.size()];
        _position = 0;
        _count = 0;
    }
}
