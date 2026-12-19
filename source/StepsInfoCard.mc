import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;

// Shows today's step count followed by a foot icon, for example "8432" then a foot.
class StepsInfoCard extends InfoCard {

    // The icon is loaded once and kept, since loading resources is expensive.
    private var _icon;

    function initialize(slot as Number) {
        InfoCard.initialize(slot);
    }

    function getText() as String {
        var info = ActivityMonitor.getInfo();
        return StepsInfoCard.formatSteps(info.steps);
    }

    function hasIcon() as Boolean {
        return true;
    }

    // Draws the Material barefoot icon (see assets/material-icons).
    function drawIcon(dc as Dc, x as Number, y as Number, size as Number) as Void {
        if (_icon == null) {
            _icon = Application.loadResource(Rez.Drawables.BarefootIcon);
        }
        drawIconBitmap(dc, _icon, x, y, size);
    }

    // steps is null when the device does not report a count.
    // Below 1000 the exact count is shown (for example "8432"). From 1000 up it is shown in
    // thousands with one decimal place (for example "1.2K", "10.3K"), and a whole value drops
    // the decimal (for example "10K").
    static function formatSteps(steps) as String {
        if (steps == null) {
            return "--";
        }
        if (steps < 1000) {
            return steps.toString();
        }
        // Tenths of a thousand, rounded half up.
        var tenths = (steps + 50) / 100;
        var whole = tenths / 10;
        var fraction = tenths % 10;
        if (fraction == 0) {
            return whole.toString() + "K";
        }
        return whole.toString() + "." + fraction.toString() + "K";
    }
}
