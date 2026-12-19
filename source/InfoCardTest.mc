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
function testEllipsiseKeepsShortText(logger as Logger) as Boolean {
    return InfoCard.ellipsise("Sat 19", 10).equals("Sat 19");
}

(:test)
function testEllipsiseShortensLongText(logger as Logger) as Boolean {
    var shortened = InfoCard.ellipsise("Saturday 19", 8);
    logger.debug("shortened: " + shortened);
    return shortened.equals("Satur...");
}

(:test)
function testEllipsiseWithNoRoomIsEmpty(logger as Logger) as Boolean {
    return InfoCard.ellipsise("Saturday 19", 0).equals("");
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
