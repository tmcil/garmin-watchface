import Toybox.Graphics;
import Toybox.Lang;

class InfoCardException extends Lang.Exception {
    function initialize(msg as String) {
        Exception.initialize();
        self.mMessage = msg;
    }
}

// A card is a filled capsule holding one line of text, optionally followed by an icon, placed
// in one of the eight slots. Subclasses override getText() for the text and, when they want an
// icon, hasIcon() and drawIcon(). Every size is a percentage of the card height (which is itself
// a percentage of the dial radius), so the text and icon scale with the card's size setting.
// The text is never cut short: if it does not fit at the normal size, the font is made smaller.
class InfoCard {

    const WIDTH_PERCENT = 70;
    const HEIGHT_PERCENT = 22;
    // Space kept clear between the content and each end of the capsule, as a percentage of the
    // card height. The capsule is no wider than WIDTH_PERCENT, and otherwise fits its content.
    const PADDING_PERCENT = 20;
    // Margin changes, as percentages of the dial radius (about 1% is 2 px on the 390 px vivoactive 6).
    // The vertical margin above and below the text is reduced by this much on each side.
    const VERTICAL_MARGIN_REDUCTION_PERCENT = 1;
    // The side margin, left and right of the text, is increased by this much on each side.
    const SIDE_MARGIN_INCREASE_PERCENT = 2;
    // Text height (font size) as a percentage of the card height, when the text fits at that size.
    const TEXT_SIZE_PERCENT = 50;
    // Icon square as a percentage of the card height.
    const ICON_PERCENT = 70;
    // Gap between text and icon as a percentage of the card height.
    const GAP_PERCENT = 12;
    // Scalable face names from the vivoactive 6 device reference, tried in order.
    const FONT_FACES = ["RobotoRegular", "Roboto-Regular"];
    // Built-in fonts, largest first. Used only if the device has no scalable font.
    const BUILT_IN_FONTS = [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
    // Text may use this much of the card height.
    const TEXT_HEIGHT_PERCENT = 90;
    private var _slot as Number;
    // Colours from the colour settings. A card without its own background is filled with the
    // face background, so it blends into the face.
    private var _colours as ColourScheme = ColourScheme.defaults();
    // Card size as a percentage of the default size.
    private var _scalePercent as Number = 100;
    // Whether the card has its own background. When false it blends into the face.
    private var _hasBackground as Boolean = true;
    // Distance of the card centre from the watch centre, as a percentage of the radius.
    private var _distancePercent as Number = CardSlots.DEFAULT_DISTANCE_PERCENT;
    // Threshold filter (see CardFilter). The card is shown only when its value passes.
    private var _filterMode as Number = CardFilter.MODE_ALWAYS;
    private var _filterThreshold as Number = 0;

    function initialize(slot as Number) {
        if (!CardSlots.isValid(slot)) {
            throw new InfoCardException("Card slot out of range: " + slot);
        }
        _slot = slot;
    }

    function getSlot() as Number {
        return _slot;
    }

    function setBackground(show as Boolean) as Void {
        _hasBackground = show;
    }

    function setColours(colours as ColourScheme) as Void {
        _colours = colours;
    }

    function setFilter(mode as Number, threshold as Number) as Void {
        _filterMode = mode;
        _filterThreshold = threshold;
    }

    // The card's numeric value, for threshold filters. Cards that have no numeric value keep the
    // default (null) and do not support filters.
    function numericValue() {
        return null;
    }

    // Whether this card supports threshold filters. Cards without a numeric value ignore them.
    function supportsFilter() as Boolean {
        return false;
    }

    // Whether the card is shown: always, unless a threshold filter is set and not met.
    function isVisible() as Boolean {
        if (_filterMode == CardFilter.MODE_ALWAYS || !supportsFilter()) {
            return true;
        }
        return CardFilter.passes(_filterMode, _filterThreshold, numericValue());
    }

    function hasBackground() as Boolean {
        return _hasBackground;
    }

    function setScale(percent as Number) as Void {
        _scalePercent = percent;
    }

    function setDistance(percent as Number) as Void {
        _distancePercent = percent;
    }

    function getText() as String {
        return "";
    }

    // Whether drawIcon() draws anything after the text.
    function hasIcon() as Boolean {
        return false;
    }

    // Draws the icon in a square whose top-left corner is (x, y) and whose side is size.
    function drawIcon(dc as Dc, x as Number, y as Number, size as Number) as Void {
    }

    // Draws an SVG icon scaled to fill the square. The icon is drawn at its own size and then
    // scaled, so it stays in proportion whatever size the card is.
    function drawIconBitmap(dc as Dc, bitmap, x as Number, y as Number, size as Number) as Void {
        var bitmapWidth = bitmap.getWidth();
        if (bitmapWidth < 1) {
            return;
        }
        var scale = size.toFloat() / bitmapWidth.toFloat();
        var transform = new Graphics.AffineTransform();
        transform.scale(scale, scale);
        // The icons are grayscale, so the primary colour tints them.
        dc.drawBitmap2(x, y, bitmap, {:transform => transform, :tintColor => _colours.getPrimary()});
    }

    function draw(dc as Dc, cx as Number, cy as Number, radius as Number) as Void {
        if (!isVisible()) {
            return;
        }
        var centre = CardSlots.centreAt(_slot, cx, cy, radius, _distancePercent);
        var maxWidth = (radius * WIDTH_PERCENT * _scalePercent) / 10000;
        var height = (radius * HEIGHT_PERCENT * _scalePercent) / 10000;
        var showIcon = hasIcon();
        var text = getText();
        var iconSize = (height * ICON_PERCENT) / 100;
        // A gap only separates the icon from text, so an icon-only card has no gap.
        var gap = (showIcon && text.length() > 0) ? (height * GAP_PERCENT) / 100 : 0;
        var iconSpace = showIcon ? iconSize + gap : 0;
        var padding = (height * PADDING_PERCENT) / 100 + (radius * SIDE_MARGIN_INCREASE_PERCENT * _scalePercent) / 10000;
        var verticalReduction = (radius * VERTICAL_MARGIN_REDUCTION_PERCENT * _scalePercent) / 10000;
        var capsuleHeight = height - 2 * verticalReduction;

        var maxTextWidth = maxWidth - 2 * padding - iconSpace;
        var font = fittedFont(dc, text, height, maxTextWidth);
        var textWidth = dc.getTextDimensions(text, font)[0];
        var contentWidth = textWidth + iconSpace;

        // The capsule hugs its content, with the padding on each side, up to the maximum width.
        var width = contentWidth + 2 * padding;
        if (width > maxWidth) {
            width = maxWidth;
        }
        var left = centre[0] - contentWidth / 2;

        var fill = _hasBackground ? _colours.getSecondary() : _colours.getBackground();
        dc.setColor(fill, Graphics.COLOR_BLACK);
        dc.fillRoundedRectangle(centre[0] - width / 2, centre[1] - capsuleHeight / 2, width, capsuleHeight, capsuleHeight / 2);

        dc.setColor(_colours.getPrimary(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, centre[1], font, text, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        if (showIcon) {
            drawIcon(dc, left + textWidth + gap, centre[1] - iconSize / 2, iconSize);
        }
    }

    // The font for the text, so that it fits both the width and the height of the text area.
    // With a scalable font, the size starts at the normal size for this card height and only
    // goes down when needed, so every card keeps the same proportions and no text is cut short.
    function fittedFont(dc as Dc, text as String, cardHeight as Number, maxWidth as Number) {
        var maxHeight = (cardHeight * TEXT_HEIGHT_PERCENT) / 100;
        var size = (cardHeight * TEXT_SIZE_PERCENT) / 100;
        if (size < 1) {
            size = 1;
        }
        var font = vectorFont(size);
        if (font == null) {
            return builtInFontThatFits(dc, text, maxWidth, maxHeight);
        }
        while (size > 1 && !fitsInside(dc, text, font, maxWidth, maxHeight)) {
            size = size - 1 - size / 10;
            if (size < 1) {
                size = 1;
            }
            font = vectorFont(size);
        }
        return font;
    }

    function fitsInside(dc as Dc, text as String, font, maxWidth as Number, maxHeight as Number) as Boolean {
        var dimensions = dc.getTextDimensions(text, font);
        return dimensions[0] <= maxWidth && dimensions[1] <= maxHeight;
    }

    function builtInFontThatFits(dc as Dc, text as String, maxWidth as Number, maxHeight as Number) {
        for (var i = 0; i < BUILT_IN_FONTS.size(); i++) {
            if (fitsInside(dc, text, BUILT_IN_FONTS[i], maxWidth, maxHeight)) {
                return BUILT_IN_FONTS[i];
            }
        }
        return Graphics.FONT_XTINY;
    }

    // A scalable font of the given size in pixels, or null if the device has none.
    function vectorFont(size as Number) {
        try {
            var font = Graphics.getVectorFont({:face => FONT_FACES, :size => size});
            if (font != null) {
                return font;
            }
        } catch (e) {
            // No scalable font matches; the caller uses a built-in font instead.
        }
        return null;
    }
}
