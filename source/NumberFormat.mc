import Toybox.Lang;

// Formats a whole number for the cards. Below 1000 the exact integer is shown (for example
// "832"). From 1000 up it is shown in thousands with one decimal place (for example "1.2K",
// "10.3K"), and a whole value drops the decimal (for example "10K"). Halves round up.
module NumberFormat {

    function compact(value as Number) as String {
        if (value < 1000) {
            return value.toString();
        }
        // Tenths of a thousand, rounded half up.
        var tenths = (value + 50) / 100;
        var whole = tenths / 10;
        var fraction = tenths % 10;
        if (fraction == 0) {
            return whole.toString() + "K";
        }
        return whole.toString() + "." + fraction.toString() + "K";
    }
}
