import Toybox.Lang;

// A card can be shown only when its value is above or below a threshold. Filters are strict: a
// value equal to the threshold does not pass. A card whose value is unknown does not pass a
// threshold filter, because the condition cannot be confirmed.
module CardFilter {

    const MODE_ALWAYS = 0;
    const MODE_ABOVE = 1;
    const MODE_BELOW = 2;

    function passes(mode as Number, threshold as Number, value) as Boolean {
        if (mode == MODE_ALWAYS) {
            return true;
        }
        if (value == null) {
            return false;
        }
        if (mode == MODE_ABOVE) {
            return value > threshold;
        }
        if (mode == MODE_BELOW) {
            return value < threshold;
        }
        return true;
    }
}
