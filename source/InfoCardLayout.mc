import Toybox.Graphics;
import Toybox.Lang;

// Holds at most one card per slot and draws every card that is set.
class InfoCardLayout {

    private var _cards as Array<InfoCard?>;

    function initialize() {
        _cards = new [CardSlots.SLOT_COUNT];
    }

    // Places a card in its slot, replacing any card already there.
    function setCard(card as InfoCard) as Void {
        _cards[card.getSlot()] = card;
    }

    function clearSlot(slot as Number) as Void {
        if (!CardSlots.isValid(slot)) {
            throw new InfoCardException("Card slot out of range: " + slot);
        }
        _cards[slot] = null;
    }

    function getCard(slot as Number) as InfoCard? {
        if (!CardSlots.isValid(slot)) {
            throw new InfoCardException("Card slot out of range: " + slot);
        }
        return _cards[slot];
    }

    function drawAll(dc as Dc, cx as Number, cy as Number, radius as Number) as Void {
        for (var slot = 0; slot < CardSlots.SLOT_COUNT; slot++) {
            var card = _cards[slot];
            if (card != null) {
                card.draw(dc, cx, cy, radius);
            }
        }
    }
}
