import Toybox.Lang;
import Toybox.Math;

// Eight information-card slots, spaced 45 degrees apart and numbered clockwise
// from 12 o'clock: 0 = 12, 1 = 1:30, 2 = 3, 3 = 4:30, 4 = 6, 5 = 7:30, 6 = 9, 7 = 10:30.
module CardSlots {

    const SLOT_COUNT = 8;
    const ANGLE_STEP_DEGREES = 45.0;

    // Distance from the watch centre to a card's centre, as a percentage of the radius. This is
    // the default; the phone setting "cardDistancePercent" overrides it.
    const DEFAULT_DISTANCE_PERCENT = 50;
    const MIN_DISTANCE_PERCENT = 20;
    const MAX_DISTANCE_PERCENT = 70;

    function isValid(slot as Number) as Boolean {
        return slot >= 0 && slot < SLOT_COUNT;
    }

    // Angle in radians, zero at 12 o'clock and increasing clockwise on screen.
    function angleFor(slot as Number) as Float {
        return slot * ANGLE_STEP_DEGREES * Math.PI / 180.0 - Math.PI / 2.0;
    }

    // Centre point, in screen pixels, of a card in the given slot. Rounded, not truncated,
    // so opposite slots are symmetric about the centre.
    function centreFor(slot as Number, cx as Number, cy as Number, radius as Number) as Array<Number> {
        return centreAt(slot, cx, cy, radius, DEFAULT_DISTANCE_PERCENT);
    }

    // As centreFor, with the card's distance from the centre given as a percentage of the radius.
    function centreAt(slot as Number, cx as Number, cy as Number, radius as Number, distancePercent as Number) as Array<Number> {
        var distance = radius * distancePercent / 100.0;
        var angle = angleFor(slot);
        return [
            cx + Math.round(Math.cos(angle) * distance).toNumber(),
            cy + Math.round(Math.sin(angle) * distance).toNumber()
        ];
    }
}
