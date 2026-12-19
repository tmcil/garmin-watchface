import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.SensorHistory;

// One card for each health and activity metric from the Connect IQ API: a value followed by an
// icon. The metric is one of the CardFactory.COMPONENT_* values from CardFactory.COMPONENT_CALORIES
// up to CardFactory.COMPONENT_SPO2. A value the device does not report shows "--".
class MetricInfoCard extends InfoCard {

    // Heart rate outside these limits (beats per minute) switches the icon to the pulse alert.
    private const HEART_RATE_HIGH = 150;
    private const HEART_RATE_LOW = 40;

    private var _metric as Number;
    // Set by getText() when the heart rate is outside the limits.
    private var _alert as Boolean = false;
    // The icon is loaded once per id and kept, since loading resources is expensive.
    private var _iconId;
    private var _icon;

    function initialize(slot as Number, metric as Number) {
        InfoCard.initialize(slot);
        _metric = metric;
    }

    function getMetric() as Number {
        return _metric;
    }

    // Any failure reads as "--". Note that reading a field the device does not have ends the app
    // with "symbol not found", which this cannot catch, so such fields must not be read at all.
    function getText() as String {
        _alert = false;
        try {
            return readText();
        } catch (ex) {
            return "--";
        }
    }

    private function readText() as String {
        var info = ActivityMonitor.getInfo();
        if (_metric == CardFactory.COMPONENT_CALORIES) {
            return MetricInfoCard.formatCount(info.calories);
        }
        if (_metric == CardFactory.COMPONENT_DISTANCE) {
            return MetricInfoCard.formatDistance(info.distance);
        }
        // The SDK does not list floors climbed or descended for vivoactive 6, and reading them
        // there stops the app, so they show "--" until the device supports them.
        if (_metric == CardFactory.COMPONENT_FLOORS_CLIMBED || _metric == CardFactory.COMPONENT_FLOORS_DESCENDED) {
            return "--";
        }
        if (_metric == CardFactory.COMPONENT_ACTIVE_MINUTES) {
            var minutes = (info has :activeMinutesDay) ? info.activeMinutesDay : null;
            return minutes == null ? "--" : MetricInfoCard.formatCount(minutes.total);
        }
        if (_metric == CardFactory.COMPONENT_STRESS) {
            return (info has :stressScore) ? MetricInfoCard.formatCount(info.stressScore) : "--";
        }
        if (_metric == CardFactory.COMPONENT_RESPIRATION) {
            return (info has :respirationRate) ? MetricInfoCard.formatCount(info.respirationRate) : "--";
        }
        if (_metric == CardFactory.COMPONENT_TIME_TO_RECOVERY) {
            return (info has :timeToRecovery) ? MetricInfoCard.formatHours(info.timeToRecovery) : "--";
        }
        if (_metric == CardFactory.COMPONENT_HEART_RATE) {
            var heartRate = MetricInfoCard.latestHeartRate();
            _alert = heartRate != null && (heartRate > HEART_RATE_HIGH || heartRate < HEART_RATE_LOW);
            return MetricInfoCard.formatCount(heartRate);
        }
        if (_metric == CardFactory.COMPONENT_BODY_BATTERY) {
            return MetricInfoCard.formatCount(MetricInfoCard.latestBodyBattery());
        }
        // getTemperatureHistory is not available on vivoactive 6 (the app stops with "symbol not
        // found"), so temperature shows "--".
        if (_metric == CardFactory.COMPONENT_TEMPERATURE) {
            return "--";
        }
        if (_metric == CardFactory.COMPONENT_SPO2) {
            return MetricInfoCard.formatPercent(MetricInfoCard.latestSpo2());
        }
        return "--";
    }

    function hasIcon() as Boolean {
        return true;
    }

    // Only the status metrics have a threshold; the running totals (calories, distance, floors,
    // active minutes) do not.
    function supportsFilter() as Boolean {
        return _metric == CardFactory.COMPONENT_HEART_RATE
            || _metric == CardFactory.COMPONENT_BODY_BATTERY
            || _metric == CardFactory.COMPONENT_STRESS
            || _metric == CardFactory.COMPONENT_SPO2
            || _metric == CardFactory.COMPONENT_RESPIRATION;
    }

    // The metric as a number for threshold filters, or null when it is unknown.
    function numericValue() {
        if (_metric == CardFactory.COMPONENT_HEART_RATE) {
            return MetricInfoCard.latestHeartRate();
        }
        if (_metric == CardFactory.COMPONENT_BODY_BATTERY) {
            return MetricInfoCard.latestBodyBattery();
        }
        if (_metric == CardFactory.COMPONENT_SPO2) {
            return MetricInfoCard.latestSpo2();
        }
        if (_metric == CardFactory.COMPONENT_STRESS) {
            var stressInfo = ActivityMonitor.getInfo();
            return (stressInfo has :stressScore) ? stressInfo.stressScore : null;
        }
        if (_metric == CardFactory.COMPONENT_RESPIRATION) {
            var respirationInfo = ActivityMonitor.getInfo();
            return (respirationInfo has :respirationRate) ? respirationInfo.respirationRate : null;
        }
        return null;
    }

    // Draws the Material icon for this metric (see assets/material-icons).
    function drawIcon(dc as Dc, x as Number, y as Number, size as Number) as Void {
        var iconId = MetricInfoCard.iconIdFor(_metric, _alert);
        if (_icon == null || _iconId != iconId) {
            _iconId = iconId;
            _icon = Application.loadResource(iconId);
        }
        drawIconBitmap(dc, _icon, x, y, size);
    }

    // Returns the resource id of the icon for a metric. The heart rate uses the pulse alert icon
    // when it is outside its limits.
    static function iconIdFor(metric as Number, alert as Boolean) {
        if (metric == CardFactory.COMPONENT_CALORIES) {
            return Rez.Drawables.CaloriesIcon;
        }
        if (metric == CardFactory.COMPONENT_DISTANCE) {
            return Rez.Drawables.DistanceIcon;
        }
        if (metric == CardFactory.COMPONENT_FLOORS_CLIMBED || metric == CardFactory.COMPONENT_FLOORS_DESCENDED) {
            return Rez.Drawables.FloorsIcon;
        }
        if (metric == CardFactory.COMPONENT_ACTIVE_MINUTES) {
            return Rez.Drawables.ActiveMinutesIcon;
        }
        if (metric == CardFactory.COMPONENT_STRESS) {
            return Rez.Drawables.StressIcon;
        }
        if (metric == CardFactory.COMPONENT_RESPIRATION) {
            return Rez.Drawables.RespirationIcon;
        }
        if (metric == CardFactory.COMPONENT_TIME_TO_RECOVERY) {
            return Rez.Drawables.RecoveryIcon;
        }
        if (metric == CardFactory.COMPONENT_HEART_RATE) {
            return alert ? Rez.Drawables.HeartRateAlertIcon : Rez.Drawables.HeartRateIcon;
        }
        if (metric == CardFactory.COMPONENT_BODY_BATTERY) {
            return Rez.Drawables.BodyBatteryIcon;
        }
        if (metric == CardFactory.COMPONENT_TEMPERATURE) {
            return Rez.Drawables.TemperatureIcon;
        }
        return Rez.Drawables.Spo2Icon;
    }

    // The most recent body battery sample, or null when the device does not record it.
    static function latestBodyBattery() {
        if (!(SensorHistory has :getBodyBatteryHistory)) {
            return null;
        }
        return MetricInfoCard.latestHistory(
            SensorHistory.getBodyBatteryHistory({:period => 3600, :order => SensorHistory.ORDER_NEWEST_FIRST}));
    }

    // The newest heart rate sample, or null when the device has no heart rate history.
    static function latestHeartRate() {
        if (!(SensorHistory has :getHeartRateHistory)) {
            return null;
        }
        return MetricInfoCard.latestHistory(
            SensorHistory.getHeartRateHistory({:period => 3600, :order => SensorHistory.ORDER_NEWEST_FIRST}));
    }

    // The newest SpO2 sample, or null when the device has no oxygen saturation history.
    static function latestSpo2() {
        if (!(SensorHistory has :getOxygenSaturationHistory)) {
            return null;
        }
        return MetricInfoCard.latestHistory(
            SensorHistory.getOxygenSaturationHistory({:period => 3600, :order => SensorHistory.ORDER_NEWEST_FIRST}));
    }

    // The newest sample of a sensor history iterator, or null when the device has no samples.
    // Untyped, so that a null iterator (on devices without the history) is accepted.
    static function latestHistory(history) {
        if (history == null) {
            return null;
        }
        var sample = history.next();
        return sample == null ? null : sample.data;
    }

    // A whole number in the compact format (see NumberFormat), or "--" when the device does not report it.
    static function formatCount(value) as String {
        if (value == null) {
            return "--";
        }
        return NumberFormat.compact(value.toNumber());
    }

    // Distance from centimetres, in kilometres to one decimal place, for example "3.2". The unit
    // is not shown; it follows the watch's kilometre setting.
    static function formatDistance(centimetres) as String {
        if (centimetres == null) {
            return "--";
        }
        // Tenths of a kilometre, rounded half up (1 tenth = 10000 cm).
        var tenths = (centimetres.toNumber() + 5000) / 10000;
        return (tenths / 10).toString() + "." + (tenths % 10).toString();
    }

    // Hours, for example "12h".
    static function formatHours(hours) as String {
        if (hours == null) {
            return "--";
        }
        return hours.toNumber().toString() + "h";
    }

    // Percentage, for example "98%".
    static function formatPercent(percent) as String {
        if (percent == null) {
            return "--";
        }
        return percent.toNumber().toString() + "%";
    }

    // Degrees Celsius, rounded to a whole degree, for example "21°".
    static function formatDegrees(celsius) as String {
        if (celsius == null) {
            return "--";
        }
        return Math.round(celsius).toNumber().toString() + "°";
    }
}
