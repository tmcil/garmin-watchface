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
    static function formatSteps(steps) as String {
        if (steps == null) {
            return "--";
        }
        return NumberFormat.compact(steps.toNumber());
    }
}
