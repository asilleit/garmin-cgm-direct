import Toybox.Lang;
import Toybox.Time;

class MockGlucoseSource {
    static const VALUES = [112.0f, 118.0f, 124.0f, 119.0f, 109.0f, 106.0f];
    static const TRENDS = ["stable", "rising", "rising", "stable", "falling", "falling"];
    private var _capabilities as SourceCapabilities;

    function initialize() {
        _capabilities = new SourceCapabilities(true, false, false, 30);
    }

    function getReading() as GlucoseReading {
        var now = Time.now().value();
        var slot = ((now / 30) % VALUES.size()).toNumber();
        var reading = new GlucoseReading(
            VALUES[slot],
            TRENDS[slot],
            now,
            now,
            "mock"
        );
        reading.validate(now);
        return reading;
    }

    function getState() as Number {
        return GlucoseState.LIGADO;
    }

    function getCapabilities() as SourceCapabilities {
        return _capabilities;
    }
}
