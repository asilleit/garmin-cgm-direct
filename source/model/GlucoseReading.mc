import Toybox.Lang;

class GlucoseReading {
    var valueMgdl as Float;
    var trend as String;
    var measuredAt as Number?;
    var receivedAt as Number?;
    var source as String;
    var isValid as Boolean;

    function initialize(
        valueMgdl as Float,
        trend as String,
        measuredAt as Number?,
        receivedAt as Number?,
        source as String
    ) {
        self.valueMgdl = valueMgdl;
        self.trend = trend;
        self.measuredAt = measuredAt;
        self.receivedAt = receivedAt;
        self.source = source;
        self.isValid = false;
    }

    function validate(now as Number) as Boolean {
        isValid = false;
        if (measuredAt == null || receivedAt == null) {
            return isValid;
        }
        if (measuredAt < 0 || measuredAt > now + 60) {
            return isValid;
        }
        if (valueMgdl < 40.0f || valueMgdl > 500.0f) {
            return isValid;
        }
        isValid = true;
        return isValid;
    }

    static function trendSymbol(trend as String) as String {
        if ("rising_fast".equals(trend)) { return "++"; }
        if ("rising".equals(trend)) { return "+"; }
        if ("stable".equals(trend)) { return "="; }
        if ("falling".equals(trend)) { return "-"; }
        if ("falling_fast".equals(trend)) { return "--"; }
        return "--";
    }
}
