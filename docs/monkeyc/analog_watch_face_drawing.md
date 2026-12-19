# Drawing an Analogue Watch Face

Custom watch faces can draw directly to the screen in `onUpdate` using the
`Graphics.Dc` drawing methods. Set the foreground and background colors before
clearing the display, then use `setPenWidth` and `drawLine` to render hands.

Convert a hand's time value to an angle in radians, with zero at 12 o'clock:

```monkeyc
var angle = (timeFraction * 2.0 * Math.PI) - (Math.PI / 2.0);
var endX = centerX + Math.round(Math.cos(angle) * length);
var endY = centerY + Math.round(Math.sin(angle) * length);
dc.drawLine(centerX, centerY, endX, endY);
```

`System.getClockTime()` provides hour, minute, and second values. Include
fractions of a minute and hour when computing the longer hands for smooth
movement. Watch-face update frequency depends on the device and power state;
second-hand movement is visible while the device requests frequent updates.
