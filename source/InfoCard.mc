import Toybox.Graphics;
import Toybox.Lang;

class InfoCardException extends Lang.Exception {
    function initialize(msg as String) {
        Exception.initialize();
        self.mMessage = msg;
    }
}

// A card is a filled capsule with one line of centred text, placed in one of the eight slots.
// Subclasses override getText() to supply the text. Every size is a percentage of the dial
// radius, so cards scale with any screen size.
class InfoCard {

    const WIDTH_PERCENT = 54;
    const HEIGHT_PERCENT = 22;
    // Space kept clear on each side of the text, as a percentage of the capsule width.
    const TEXT_PADDING_PERCENT = 12;
    const BACKGROUND_COLOUR = 0x2E302E;
    const TEXT_COLOUR = 0xE6E6E6;

    private var _slot as Number;

    function initialize(slot as Number) {
        if (!CardSlots.isValid(slot)) {
            throw new InfoCardException("Card slot out of range: " + slot);
        }
        _slot = slot;
    }

    function getSlot() as Number {
        return _slot;
    }

    function getText() as String {
        return "";
    }

    function draw(dc as Dc, cx as Number, cy as Number, radius as Number) as Void {
        var centre = CardSlots.centreFor(_slot, cx, cy, radius);
        var width = (radius * WIDTH_PERCENT) / 100;
        var height = (radius * HEIGHT_PERCENT) / 100;
        var textWidth = width - (width * 2 * TEXT_PADDING_PERCENT) / 100;

        var fitted = InfoCard.fitText(dc, getText(), textWidth, height);

        dc.setColor(BACKGROUND_COLOUR, Graphics.COLOR_BLACK);
        dc.fillRoundedRectangle(centre[0] - width / 2, centre[1] - height / 2, width, height, height / 2);
        dc.setColor(TEXT_COLOUR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centre[0], centre[1], fitted[0], fitted[1], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Font sizes to try, largest first.
    static function fontCandidates() as Array {
        return [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
    }

    // Returns [font, text]. Uses the largest font that fits the whole text. If none fits,
    // uses the smallest font and shortens the text with "..." until it fits.
    static function fitText(dc as Dc, text as String, maxWidth as Number, maxHeight as Number) as Array {
        var fonts = fontCandidates();
        for (var i = 0; i < fonts.size(); i++) {
            if (fits(dc, text, fonts[i], maxWidth, maxHeight)) {
                return [fonts[i], text];
            }
        }

        var font = fonts[fonts.size() - 1];
        var keep = text.length();
        var shortened = text;
        while (shortened.length() > 0 && !fits(dc, shortened, font, maxWidth, maxHeight)) {
            keep--;
            shortened = ellipsise(text, keep);
        }
        return [font, shortened];
    }

    static function fits(dc as Dc, text as String, font, maxWidth as Number, maxHeight as Number) as Boolean {
        var size = dc.getTextDimensions(text, font);
        return size[0] <= maxWidth && size[1] <= maxHeight;
    }

    // Shortens text to at most maxChars characters, ending in "..." when it is cut.
    static function ellipsise(text as String, maxChars as Number) as String {
        if (text.length() <= maxChars) {
            return text;
        }
        if (maxChars <= 0) {
            return "";
        }
        if (maxChars <= 3) {
            return "...".substring(0, maxChars);
        }
        return text.substring(0, maxChars - 3) + "...";
    }
}
