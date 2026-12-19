# Data Cards

The watch face draws reusable data cards directly from `onUpdate`. A card
renders a filled capsule and centered text using
`Graphics.Dc.fillRoundedRectangle` and `drawText`.

The date card uses `Time.Gregorian.info(Time.now(), Time.FORMAT_MEDIUM)` to
obtain the localized abbreviated weekday and numeric day for display.
