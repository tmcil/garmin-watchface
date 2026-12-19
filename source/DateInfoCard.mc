import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Shows the abbreviated weekday and day of month, for example "Sat 19".
class DateInfoCard extends InfoCard {

    function initialize(slot as Number) {
        InfoCard.initialize(slot);
    }

    function getText() as String {
        var info = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        return DateInfoCard.formatDate(info.day_of_week, info.day);
    }

    // Builds the card text. FORMAT_MEDIUM normally gives the weekday already localised,
    // so it is used as given. If a number (1 = Sunday) is given instead, it is looked up
    // in the English names below.
    static function formatDate(dayOfWeek, day as Number) as String {
        var weekday;
        if (dayOfWeek instanceof String) {
            weekday = dayOfWeek;
        } else {
            weekday = DateInfoCard.englishDayNames()[dayOfWeek - 1];
        }
        return weekday + " " + day.toString();
    }

    static function englishDayNames() as Array {
        return ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
    }
}
