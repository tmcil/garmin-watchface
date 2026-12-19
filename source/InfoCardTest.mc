import Toybox.Lang;
import Toybox.Test;

// Unit tests for the card library. They run only in a build made with --unit-test.
// Text fitting needs a Dc, so it is checked on the simulator rather than here.

(:test)
function testSlotZeroIsAtTwelveOClock(logger as Logger) as Boolean {
    var centre = CardSlots.centreFor(0, 100, 100, 100);
    logger.debug("slot 0 centre: " + centre[0] + "," + centre[1]);
    return centre[0] == 100 && centre[1] < 100;
}

(:test)
function testSlotTwoIsAtThreeOClock(logger as Logger) as Boolean {
    var centre = CardSlots.centreFor(2, 100, 100, 100);
    logger.debug("slot 2 centre: " + centre[0] + "," + centre[1]);
    return centre[0] > 100 && centre[1] == 100;
}

(:test)
function testSlotFourIsAtSixOClock(logger as Logger) as Boolean {
    var centre = CardSlots.centreFor(4, 100, 100, 100);
    logger.debug("slot 4 centre: " + centre[0] + "," + centre[1]);
    return centre[0] == 100 && centre[1] > 100;
}

(:test)
function testSlotSixIsAtNineOClock(logger as Logger) as Boolean {
    var centre = CardSlots.centreFor(6, 100, 100, 100);
    logger.debug("slot 6 centre: " + centre[0] + "," + centre[1]);
    return centre[0] < 100 && centre[1] == 100;
}

// Slot 1 is 45 degrees from both axes, so its offsets match within one pixel of rounding.
(:test)
function testDiagonalSlotIsAtOneThirtyOClock(logger as Logger) as Boolean {
    var centre = CardSlots.centreFor(1, 100, 100, 100);
    var dx = centre[0] - 100;
    var dy = 100 - centre[1];
    logger.debug("slot 1 offsets: " + dx + "," + dy);
    var diff = dx - dy;
    if (diff < 0) {
        diff = -diff;
    }
    return dx > 0 && dy > 0 && diff <= 1;
}

(:test)
function testDistanceSettingMovesCardsOutward(logger as Logger) as Boolean {
    var near = CardSlots.centreAt(2, 100, 100, 100, 40);
    var far = CardSlots.centreAt(2, 100, 100, 100, 60);
    logger.debug("slot 2 at 40%: " + near[0] + ", at 60%: " + far[0]);
    return near[0] == 140 && far[0] == 160;
}

(:test)
function testOppositeSlotsAreSymmetric(logger as Logger) as Boolean {
    var a = CardSlots.centreFor(1, 100, 100, 100);
    var b = CardSlots.centreFor(5, 100, 100, 100);
    logger.debug("slot 1: " + a[0] + "," + a[1] + " slot 5: " + b[0] + "," + b[1]);
    return (a[0] - 100) == (100 - b[0]) && (a[1] - 100) == (100 - b[1]);
}

(:test)
function testOutOfRangeSlotIsRejected(logger as Logger) as Boolean {
    try {
        new InfoCard(8);
    } catch (ex instanceof InfoCardException) {
        return true;
    }
    logger.error("slot 8 was accepted");
    return false;
}

(:test)
function testLayoutReplacesCardInSameSlot(logger as Logger) as Boolean {
    var layout = new InfoCardLayout();
    var first = new DateInfoCard(2);
    var second = new InfoCard(2);
    layout.setCard(first);
    layout.setCard(second);
    return layout.getCard(2) == second;
}

(:test)
function testClearSlotRemovesCard(logger as Logger) as Boolean {
    var layout = new InfoCardLayout();
    layout.setCard(new DateInfoCard(5));
    layout.clearSlot(5);
    return layout.getCard(5) == null;
}

(:test)
function testDateUsesLocalisedWeekday(logger as Logger) as Boolean {
    return DateInfoCard.formatDate("Sat", 19).equals("Sat 19");
}

// Gregorian day_of_week 7 is Saturday when 1 is Sunday.
(:test)
function testDateFallsBackToNumericWeekday(logger as Logger) as Boolean {
    var text = DateInfoCard.formatDate(7, 19);
    logger.debug("numeric weekday text: " + text);
    return text.equals("Sat 19");
}

(:test)
function testStepsShowsCountInThousands(logger as Logger) as Boolean {
    return StepsInfoCard.formatSteps(8432).equals("8.4K");
}

(:test)
function testStepsShowsExactCountBelowThousand(logger as Logger) as Boolean {
    return StepsInfoCard.formatSteps(999).equals("999") && StepsInfoCard.formatSteps(0).equals("0");
}

function testStepsShowsThousandsWithOneDecimal(logger as Logger) as Boolean {
    return StepsInfoCard.formatSteps(1000).equals("1K")
        && StepsInfoCard.formatSteps(1234).equals("1.2K")
        && StepsInfoCard.formatSteps(1250).equals("1.3K")
        && StepsInfoCard.formatSteps(10349).equals("10.3K")
        && StepsInfoCard.formatSteps(8500).equals("8.5K");
}

function testStepsShowsPlaceholderWhenUnknown(logger as Logger) as Boolean {
    return StepsInfoCard.formatSteps(null).equals("--");
}

(:test)
function testBatteryIconIsAlertWhenLow(logger as Logger) as Boolean {
    return BatteryInfoCard.iconIdFor(9.4) == Rez.Drawables.BatteryAlertIcon
        && BatteryInfoCard.iconIdFor(null) == Rez.Drawables.BatteryAlertIcon;
}

(:test)
function testBatteryIconStepsUpWithCharge(logger as Logger) as Boolean {
    return BatteryInfoCard.iconIdFor(10) == Rez.Drawables.Battery1Icon
        && BatteryInfoCard.iconIdFor(45) == Rez.Drawables.Battery3Icon
        && BatteryInfoCard.iconIdFor(79.6) == Rez.Drawables.Battery5Icon
        && BatteryInfoCard.iconIdFor(95) == Rez.Drawables.BatteryFullIcon;
}

(:test)
function testSmallScaleIsEightyPercent(logger as Logger) as Boolean {
    return CardFactory.scalePercentFor(CardFactory.SCALE_SMALL) == 80;
}

(:test)
function testLargeScaleIsOneHundredTwentyPercent(logger as Logger) as Boolean {
    return CardFactory.scalePercentFor(CardFactory.SCALE_LARGE) == 120;
}

(:test)
function testNoneComponentCreatesNoCard(logger as Logger) as Boolean {
    return CardFactory.create(CardFactory.COMPONENT_NONE, 2, CardFactory.SCALE_MEDIUM) == null;
}

(:test)
function testUnknownComponentCreatesNoCard(logger as Logger) as Boolean {
    return CardFactory.create(16, 2, CardFactory.SCALE_MEDIUM) == null;
}

(:test)
function testComponentCreatesMatchingCard(logger as Logger) as Boolean {
    var date = CardFactory.create(CardFactory.COMPONENT_DATE, 2, CardFactory.SCALE_MEDIUM);
    var steps = CardFactory.create(CardFactory.COMPONENT_STEPS, 2, CardFactory.SCALE_MEDIUM);
    var battery = CardFactory.create(CardFactory.COMPONENT_BATTERY, 2, CardFactory.SCALE_MEDIUM);
    return date instanceof DateInfoCard && steps instanceof StepsInfoCard && battery instanceof BatteryInfoCard;
}

(:test)
function testCardHasBackgroundByDefault(logger as Logger) as Boolean {
    var card = new DateInfoCard(2);
    return card.hasBackground();
}

(:test)
function testBackgroundCanBeTurnedOff(logger as Logger) as Boolean {
    var card = new DateInfoCard(2);
    card.setBackground(false);
    return !card.hasBackground();
}

(:test)
function testBlendScalesEachChannel(logger as Logger) as Boolean {
    return ColourScheme.blend(0xFFFFFF, 50) == 0x7F7F7F
        && ColourScheme.blend(0xFFB000, 100) == 0xFFB000
        && ColourScheme.blend(0xFFFFFF, 0) == 0x000000;
}

(:test)
function testUnknownColourIndexUsesWhite(logger as Logger) as Boolean {
    return ColourScheme.baseColour(99) == 0xFFFFFF && ColourScheme.baseColour(-1) == 0xFFFFFF
        && ColourScheme.baseColour(11) == 0x00C9A7;
}

(:test)
function testColourDefaultsMatchFirstVersion(logger as Logger) as Boolean {
    var scheme = ColourScheme.defaults();
    logger.debug("defaults: " + scheme.getPrimary() + " " + scheme.getSecondary() + " " + scheme.getBackground());
    return scheme.getPrimary() == 0xF2F2F2 && scheme.getSecondary() == 0x595959 && scheme.getBackground() == 0x000000;
}

(:test)
function testMetricCountShowsPlaceholderWhenUnknown(logger as Logger) as Boolean {
    return MetricInfoCard.formatCount(null).equals("--") && MetricInfoCard.formatCount(320).equals("320");
}

(:test)
function testMetricCountUsesThousandsFromOneThousand(logger as Logger) as Boolean {
    return MetricInfoCard.formatCount(999).equals("999")
        && MetricInfoCard.formatCount(1000).equals("1K")
        && MetricInfoCard.formatCount(2350).equals("2.4K")
        && MetricInfoCard.formatCount(12000).equals("12K");
}

(:test)
function testMetricDistanceRoundsToTenthOfKilometre(logger as Logger) as Boolean {
    return MetricInfoCard.formatDistance(320000).equals("3.2")
        && MetricInfoCard.formatDistance(0).equals("0.0")
        && MetricInfoCard.formatDistance(1254999).equals("12.5")
        && MetricInfoCard.formatDistance(null).equals("--");
}

(:test)
function testMetricHoursAndDegrees(logger as Logger) as Boolean {
    return MetricInfoCard.formatHours(12).equals("12h")
        && MetricInfoCard.formatHours(null).equals("--")
        && MetricInfoCard.formatDegrees(21.4).equals("21°")
        && MetricInfoCard.formatDegrees(null).equals("--");
}

(:test)
function testHeartRateUsesAlertIconOutsideLimits(logger as Logger) as Boolean {
    return MetricInfoCard.iconIdFor(CardFactory.COMPONENT_HEART_RATE, true) == Rez.Drawables.HeartRateAlertIcon
        && MetricInfoCard.iconIdFor(CardFactory.COMPONENT_HEART_RATE, false) == Rez.Drawables.HeartRateIcon
        && MetricInfoCard.iconIdFor(CardFactory.COMPONENT_FLOORS_DESCENDED, false) == Rez.Drawables.FloorsIcon;
}

(:test)
function testFilterAlwaysPasses(logger as Logger) as Boolean {
    return CardFilter.passes(CardFilter.MODE_ALWAYS, 50, null) && CardFilter.passes(CardFilter.MODE_ALWAYS, 50, 10);
}

(:test)
function testFilterAboveIsStrict(logger as Logger) as Boolean {
    return CardFilter.passes(CardFilter.MODE_ABOVE, 50, 51)
        && !CardFilter.passes(CardFilter.MODE_ABOVE, 50, 50)
        && !CardFilter.passes(CardFilter.MODE_ABOVE, 50, 49);
}

(:test)
function testFilterBelowIsStrict(logger as Logger) as Boolean {
    return CardFilter.passes(CardFilter.MODE_BELOW, 50, 49)
        && !CardFilter.passes(CardFilter.MODE_BELOW, 50, 50)
        && !CardFilter.passes(CardFilter.MODE_BELOW, 50, 51);
}

(:test)
function testFilterHidesUnknownValue(logger as Logger) as Boolean {
    return !CardFilter.passes(CardFilter.MODE_ABOVE, 50, null) && !CardFilter.passes(CardFilter.MODE_BELOW, 50, null);
}
