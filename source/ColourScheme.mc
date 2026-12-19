import Toybox.Lang;

// The watch face colours. The user picks one base colour and three alphas (0 to 100 percent):
//   primary    hour and minute hands, the centre dot, card text and card foreground
//   secondary  tick marks, the second hand and card backgrounds
//   background the face itself
// Each colour is the base colour scaled by its alpha and drawn on top of black. The primary,
// secondary and background colours are therefore ready-to-use RGB values.
class ColourScheme {

    private var _primary as Number;
    private var _secondary as Number;
    private var _background as Number;

    function initialize(primary as Number, secondary as Number, background as Number) {
        _primary = primary;
        _secondary = secondary;
        _background = background;
    }

    function getPrimary() as Number {
        return _primary;
    }

    function getSecondary() as Number {
        return _secondary;
    }

    function getBackground() as Number {
        return _background;
    }

    // Builds a scheme from the settings. colourIndex picks the base colour (see baseColour), and
    // each alpha is a percentage from 0 to 100.
    static function build(colourIndex as Number, primaryAlpha as Number, secondaryAlpha as Number, backgroundAlpha as Number) as ColourScheme {
        var base = ColourScheme.baseColour(colourIndex);
        return new ColourScheme(
            ColourScheme.blend(base, primaryAlpha),
            ColourScheme.blend(base, secondaryAlpha),
            ColourScheme.blend(base, backgroundAlpha)
        );
    }

    // The defaults match the look of the first version of the face: white hands and text, grey
    // ticks and second hand, dark cards and a black face.
    static function defaults() as ColourScheme {
        return ColourScheme.build(0, 95, 35, 0);
    }

    // Reads the colour settings, falling back to the defaults for any value that is missing.
    static function fromSettings() as ColourScheme {
        return ColourScheme.build(
            CardFactory.readNumber("colour", 0),
            ColourScheme.clampAlpha(CardFactory.readNumber("primaryAlpha", 95)),
            ColourScheme.clampAlpha(CardFactory.readNumber("secondaryAlpha", 35)),
            ColourScheme.clampAlpha(CardFactory.readNumber("backgroundAlpha", 0))
        );
    }

    // The base colour for each entry in the colour setting. Unknown indexes use white.
    static function baseColour(colourIndex as Number) as Number {
        var colours = [0xFFFFFF, 0xFFB000, 0x00E5FF, 0x39FF14, 0xFF3B30, 0xFF2BD6,
            0xFFE600, 0xFF7A00, 0x3D8BFF, 0xB388FF, 0xFF6FB5, 0x00C9A7];
        if (colourIndex < 0 || colourIndex >= colours.size()) {
            return colours[0];
        }
        return colours[colourIndex];
    }

    // Scales each RGB channel of colour by alpha (percent), as if drawn over black.
    static function blend(colour as Number, alpha as Number) as Number {
        var a = ColourScheme.clampAlpha(alpha);
        var red = ((colour >> 16) & 0xFF) * a / 100;
        var green = ((colour >> 8) & 0xFF) * a / 100;
        var blue = (colour & 0xFF) * a / 100;
        return (red << 16) | (green << 8) | blue;
    }

    static function clampAlpha(alpha as Number) as Number {
        if (alpha < 0) {
            return 0;
        }
        if (alpha > 100) {
            return 100;
        }
        return alpha;
    }
}
