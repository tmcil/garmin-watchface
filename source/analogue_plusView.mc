import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Analogue watch face: a plain black dial filling the screen, with twelve
// hour markers, white hands and information cards in the card slots.
// The watch case and bezel are hardware, so they are not drawn here.
class analogue_plusView extends WatchUi.WatchFace {

    // Inner edge of the four cardinal markers (12, 3, 6, 9), as a percentage of the radius.
    const CARDINAL_TICK_INNER_PERCENT = 79;

    // Smart ticks: the centre of the number, and its font size, as percentages of the radius.
    // The centre of the smart tick number, as a percentage of the radius.
    const SMART_TICK_CENTRE_PERCENT = 88;

    function initialize() {
        WatchFace.initialize();
    }

    // The face is drawn directly in onUpdate, so no layout is needed.
    function onLayout(dc as Dc) as Void {
    }

    function onShow() as Void {
    }

    function onUpdate(dc as Dc) as Void {
        // The dial is drawn as a circle, so any other screen shows a message instead of a clipped dial.
        if (System.getDeviceSettings().screenShape != System.SCREEN_SHAPE_ROUND) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.clear();
            dc.drawText(dc.getWidth() / 2, dc.getHeight() / 2, Graphics.FONT_XTINY, "Round screens only",
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }
        var width = dc.getWidth();
        var height = dc.getHeight();
        var cx = width / 2;
        var cy = height / 2;
        // The dial fills the screen: the radius of the visible circle is the reference unit.
        var radius = (width < height ? width : height) / 2;

        // Read each update so that changes made on the phone take effect straight away.
        var colours = ColourScheme.fromSettings();
        // clear() fills with the background colour (the second argument), so the face takes the
        // background alpha.
        dc.setColor(colours.getBackground(), colours.getBackground());
        dc.clear();

        // With smart ticks on, the marker nearest the current minute is replaced by its number.
        var minute = System.getClockTime().min;
        var smartIndex = CardFactory.readNumber("smartTicks", 0) != 0 ? SmartTicks.markerIndex(minute) : -1;

        drawTicks(dc, cx, cy, radius, colours, smartIndex);
        CardFactory.buildLayout(colours).drawAll(dc, cx, cy, radius);
        drawHands(dc, cx, cy, radius, colours);
        if (smartIndex >= 0) {
            drawSmartTick(dc, cx, cy, radius, colours, smartIndex, SmartTicks.markerLabel(minute));
        }
    }

    // Twelve markers: the four cardinal ones are longer and thicker. The marker at skipIndex
    // is left out, because its number is drawn in its place (-1 leaves every marker).
    private function drawTicks(dc as Dc, cx as Number, cy as Number, radius as Number, colours as ColourScheme, skipIndex as Number) as Void {
        dc.setColor(colours.getSecondary(), Graphics.COLOR_BLACK);
        for (var hour = 0; hour < 12; hour++) {
            if (hour == skipIndex) {
                continue;
            }
            var cardinal = (hour % 3) == 0;
            var inner = cardinal ? (radius * CARDINAL_TICK_INNER_PERCENT) / 100 : (radius * 87) / 100;
            var outer = (radius * 95) / 100;
            dc.setPenWidth(cardinal ? 3 : 2);
            var angle = (hour.toFloat() / 12.0) * 2.0 * Math.PI - Math.PI / 2.0;
            var x1 = cx + (Math.cos(angle) * inner).toNumber();
            var y1 = cy + (Math.sin(angle) * inner).toNumber();
            var x2 = cx + (Math.cos(angle) * outer).toNumber();
            var y2 = cy + (Math.sin(angle) * outer).toNumber();
            dc.drawLine(x1, y1, x2, y2);
        }
    }

    // The number that replaces a marker, centred in the marker band and drawn over the hands
    // so it stays readable.
    private function drawSmartTick(dc as Dc, cx as Number, cy as Number, radius as Number, colours as ColourScheme, index as Number, text as String) as Void {
        var angle = (index.toFloat() / 12.0) * 2.0 * Math.PI - Math.PI / 2.0;
        var distance = (radius * SMART_TICK_CENTRE_PERCENT) / 100;
        var x = cx + (Math.cos(angle) * distance).toNumber();
        var y = cy + (Math.sin(angle) * distance).toNumber();
        var size = SmartTicks.fontSize(radius, CardFactory.readNumber("smartTickSize", CardFactory.SCALE_MEDIUM));
        SmartTicks.drawLabel(dc, x, y, size, text, colours.getSecondary());
    }

    private function drawHands(dc as Dc, cx as Number, cy as Number, radius as Number, colours as ColourScheme) as Void {
        var clockTime = System.getClockTime();
        var minuteFrac = (clockTime.min + clockTime.sec / 60.0) / 60.0;
        var hourFrac = ((clockTime.hour % 12) + minuteFrac) / 12.0;

        // Each hand is drawn with a background-coloured outline first, so that
        // where hands overlap, the one on top stays distinct from the one below.
        var outlineColour = colours.getBackground();

        // Hour hand: short and thick.
        var hourEnd = handEnd(cx, cy, (radius * 40) / 100, hourFrac);
        drawOutlinedLine(dc, cx, cy, hourEnd, 4, colours.getPrimary(), outlineColour);

        // Minute hand: long and thinner.
        // The minute tip reaches the inner edge of the cardinal markers.
        var minuteEnd = handEnd(cx, cy, (radius * CARDINAL_TICK_INNER_PERCENT) / 100, minuteFrac);
        drawOutlinedLine(dc, cx, cy, minuteEnd, 3, colours.getPrimary(), outlineColour);

        // Second hand: a thin straight line in the tick colour that extends past the centre.
        // It is optional, set in the watch face settings.
        if (CardFactory.readNumber("secondHand", 1) != 0) {
            var secondFrac = clockTime.sec / 60.0;
            var secondTip = handEnd(cx, cy, (radius * 85) / 100, secondFrac);
            var secondTail = handEnd(cx, cy, -(radius * 14) / 100, secondFrac);
            dc.setColor(colours.getSecondary(), Graphics.COLOR_BLACK);
            dc.setPenWidth(2);
            dc.drawLine(secondTail[0], secondTail[1], secondTip[0], secondTip[1]);
        }

        // Centre hub with its own outline.
        dc.setColor(outlineColour, Graphics.COLOR_BLACK);
        dc.fillCircle(cx, cy, 8);
        dc.setColor(colours.getPrimary(), Graphics.COLOR_BLACK);
        dc.fillCircle(cx, cy, 5);
    }

    // Draws a hand as a wider background-coloured line, then the hand itself on top.
    private function drawOutlinedLine(dc as Dc, x1 as Number, y1 as Number, end as Array<Number>, width as Number, colour as Number, outline as Number) as Void {
        dc.setColor(outline, Graphics.COLOR_BLACK);
        dc.setPenWidth(width + 4);
        dc.drawLine(x1, y1, end[0], end[1]);
        dc.setColor(colour, Graphics.COLOR_BLACK);
        dc.setPenWidth(width);
        dc.drawLine(x1, y1, end[0], end[1]);
    }

    // Returns the end point of a hand given a fraction of a full turn (0 = 12 o'clock).
    private function handEnd(cx as Number, cy as Number, length as Number, frac as Float) as Array<Number> {
        var angle = frac * 2.0 * Math.PI - Math.PI / 2.0;
        return [
            cx + (Math.cos(angle) * length).toNumber(),
            cy + (Math.sin(angle) * length).toNumber()
        ];
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
    }

    function onEnterSleep() as Void {
    }

}
