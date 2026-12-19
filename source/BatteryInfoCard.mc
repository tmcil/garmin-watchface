import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Shows a battery icon that matches the charge level, for example a battery with four bars
// for a charge in the 60s. The percentage is not shown.
class BatteryInfoCard extends InfoCard {

    // The icon is loaded once per level and kept, since loading resources is expensive.
    private var _iconId;
    private var _icon;

    function initialize(slot as Number) {
        InfoCard.initialize(slot);
    }

    // The card shows only the icon, so there is no text.
    function getText() as String {
        return "";
    }

    function hasIcon() as Boolean {
        return true;
    }

    function supportsFilter() as Boolean {
        return true;
    }

    // The charge as a whole percentage, or null when the device does not report it.
    function numericValue() {
        var percent = System.getSystemStats().battery;
        return percent == null ? null : Math.round(percent).toNumber();
    }

    // Draws the Material battery icon for the current level (see assets/material-icons).
    function drawIcon(dc as Dc, x as Number, y as Number, size as Number) as Void {
        var iconId = BatteryInfoCard.iconIdFor(System.getSystemStats().battery);
        if (_icon == null || _iconId != iconId) {
            _iconId = iconId;
            _icon = Application.loadResource(iconId);
        }
        drawIconBitmap(dc, _icon, x, y, size);
    }

    // Returns the resource id of the battery icon for a charge in percent. A null charge, or a
    // very low one, shows the alert icon. The steps are: below 10 alert, then one to five bars
    // as the charge rises, then full.
    static function iconIdFor(percent) {
        if (percent == null) {
            return Rez.Drawables.BatteryAlertIcon;
        }
        var level = Math.round(percent).toNumber();
        if (level < 10) {
            return Rez.Drawables.BatteryAlertIcon;
        }
        if (level < 20) {
            return Rez.Drawables.Battery1Icon;
        }
        if (level < 40) {
            return Rez.Drawables.Battery2Icon;
        }
        if (level < 60) {
            return Rez.Drawables.Battery3Icon;
        }
        if (level < 80) {
            return Rez.Drawables.Battery4Icon;
        }
        if (level < 95) {
            return Rez.Drawables.Battery5Icon;
        }
        return Rez.Drawables.BatteryFullIcon;
    }

}
