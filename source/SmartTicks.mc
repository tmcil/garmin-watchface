import Toybox.Graphics;
import Toybox.Lang;

// Smart ticks: when enabled, the dial marker nearest the current minute (rounded down to a
// five-minute mark) is replaced by its number, so the time can be read at a glance.
// For example, 03:34 shows "30" in place of the marker at the 30-minute position.
module SmartTicks {

    // The dial marker index (0 to 11) for the minute, counted in five-minute steps.
    function markerIndex(minute as Number) as Number {
        return minute / 5;
    }

    // The number shown in place of the marker, always two digits: "00", "05", ... "55".
    function markerLabel(minute as Number) as String {
        var value = markerIndex(minute) * 5;
        if (value < 10) {
            return "0" + value.toString();
        }
        return value.toString();
    }

    // Draws the label centred on (x, y) with the given font size in pixels. Uses the same
    // scalable face as the cards, and falls back to a built-in font if the device has none.
    function drawLabel(dc as Dc, x as Number, y as Number, size as Number, text as String, colour as Number) as Void {
        var font = null;
        try {
            font = Graphics.getVectorFont({:face => ["RobotoRegular", "Roboto-Regular"], :size => size});
        } catch (e) {
            font = null;
        }
        if (font == null) {
            font = Graphics.FONT_XTINY;
        }
        dc.setColor(colour, Graphics.COLOR_BLACK);
        dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
