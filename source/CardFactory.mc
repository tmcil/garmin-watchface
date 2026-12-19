import Toybox.Application;
import Toybox.Lang;

// Builds the card layout from the phone settings. Each slot has a component (none, day and
// date, steps or battery) and a size (small, medium or large). Values come from
// resources/settings/properties.xml.
module CardFactory {

    const COMPONENT_NONE = 0;
    const COMPONENT_DATE = 1;
    const COMPONENT_STEPS = 2;
    const COMPONENT_BATTERY = 3;
    // Health and activity metrics, shown by MetricInfoCard.
    const COMPONENT_CALORIES = 4;
    const COMPONENT_DISTANCE = 5;
    const COMPONENT_FLOORS_CLIMBED = 6;
    const COMPONENT_FLOORS_DESCENDED = 7;
    const COMPONENT_ACTIVE_MINUTES = 8;
    const COMPONENT_STRESS = 9;
    const COMPONENT_RESPIRATION = 10;
    const COMPONENT_TIME_TO_RECOVERY = 11;
    const COMPONENT_HEART_RATE = 12;
    const COMPONENT_BODY_BATTERY = 13;
    const COMPONENT_TEMPERATURE = 14;
    const COMPONENT_SPO2 = 15;

    const SCALE_SMALL = 0;
    const SCALE_MEDIUM = 1;
    const SCALE_LARGE = 2;

    function scalePercentFor(scale as Number) as Number {
        if (scale == SCALE_SMALL) {
            return 80;
        }
        if (scale == SCALE_LARGE) {
            return 120;
        }
        return 100;
    }

    // Returns the card for a component in a slot, or null for an empty or unknown component.
    function create(component as Number, slot as Number, scale as Number) {
        var card = null;
        if (component == COMPONENT_DATE) {
            card = new DateInfoCard(slot);
        } else if (component == COMPONENT_STEPS) {
            card = new StepsInfoCard(slot);
        } else if (component == COMPONENT_BATTERY) {
            card = new BatteryInfoCard(slot);
        } else if (component >= COMPONENT_CALORIES && component <= COMPONENT_SPO2) {
            card = new MetricInfoCard(slot, component);
        }
        if (card != null) {
            card.setScale(scalePercentFor(scale));
        }
        return card;
    }

    // Reads every slot's settings and returns a layout holding the cards that are set.
    function buildLayout(colours as ColourScheme) as InfoCardLayout {
        var layout = new InfoCardLayout();
        var distance = readNumber("cardDistancePercent", CardSlots.DEFAULT_DISTANCE_PERCENT);
        if (distance < CardSlots.MIN_DISTANCE_PERCENT) {
            distance = CardSlots.MIN_DISTANCE_PERCENT;
        }
        if (distance > CardSlots.MAX_DISTANCE_PERCENT) {
            distance = CardSlots.MAX_DISTANCE_PERCENT;
        }
        for (var slot = 0; slot < CardSlots.SLOT_COUNT; slot++) {
            var component = readNumber("slot" + slot + "Component", COMPONENT_NONE);
            var scale = readNumber("slot" + slot + "Scale", SCALE_MEDIUM);
            var card = create(component, slot, scale);
            if (card != null) {
                card.setDistance(distance);
                card.setBackground(readNumber("slot" + slot + "Background", 1) != 0);
                card.setColours(colours);
                card.setFilter(readNumber("slot" + slot + "Filter", CardFilter.MODE_ALWAYS), readNumber("slot" + slot + "Threshold", 0));
                layout.setCard(card);
            }
        }
        return layout;
    }

    function readNumber(key as String, fallback as Number) as Number {
        var value = Application.Properties.getValue(key);
        if (value instanceof Number) {
            return value;
        }
        return fallback;
    }
}
