import Toybox.Lang;
import Toybox.Test;

// Unit tests for smart ticks. They run only in a build made with --unit-test.

(:test)
function testSmartTickUsesFiveMinuteStepBelowTheNextMark(logger as Logger) as Boolean {
    return SmartTicks.markerIndex(34) == 6 && SmartTicks.markerIndex(30) == 6 && SmartTicks.markerIndex(35) == 7;
}

(:test)
function testSmartTickLabelAtThirtyMinutes(logger as Logger) as Boolean {
    return SmartTicks.markerLabel(34).equals("30");
}

(:test)
function testSmartTickLabelIsTwoDigitsBelowTen(logger as Logger) as Boolean {
    return SmartTicks.markerLabel(8).equals("05") && SmartTicks.markerLabel(4).equals("00");
}

(:test)
function testSmartTickLabelAtFiftyAndFiftyFive(logger as Logger) as Boolean {
    return SmartTicks.markerLabel(52).equals("50") && SmartTicks.markerLabel(58).equals("55");
}

(:test)
function testSmartTickSizeMatchesCardScales(logger as Logger) as Boolean {
    return SmartTicks.fontSize(100, CardFactory.SCALE_MEDIUM) == 11
        && SmartTicks.fontSize(100, CardFactory.SCALE_SMALL) == 8
        && SmartTicks.fontSize(100, CardFactory.SCALE_LARGE) == 13;
}

(:test)
function testSmartTickLabelAtTopOfHour(logger as Logger) as Boolean {
    return SmartTicks.markerLabel(0).equals("00") && SmartTicks.markerLabel(59).equals("55");
}
