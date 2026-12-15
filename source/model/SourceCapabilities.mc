import Toybox.Lang;

class SourceCapabilities {
    var supportsTrend as Boolean;
    var supportsRequestRead as Boolean;
    var supportsNotifications as Boolean;
    var expectedIntervalSeconds as Number;

    function initialize(
        supportsTrend as Boolean,
        supportsRequestRead as Boolean,
        supportsNotifications as Boolean,
        expectedIntervalSeconds as Number
    ) {
        self.supportsTrend = supportsTrend;
        self.supportsRequestRead = supportsRequestRead;
        self.supportsNotifications = supportsNotifications;
        self.expectedIntervalSeconds = expectedIntervalSeconds;
    }
}
