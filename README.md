# Simple Watch Face

A minimal Connect IQ watch face for the Garmin vivoactive 6. It displays the
current time and date and does not request activity, location, network, or
other external data.

## Project layout

- `manifest.xml` declares the watch-face app and targets the vivoactive 6.
- `monkey.jungle` configures the source and resource directories.
- `source/Main.mc` contains the app entry point and watch-face rendering.
- `resources/` contains the app name and launcher icon.

## Build

Install the Garmin Connect IQ SDK and ensure the vivoactive 6 is available as
a build target. From the project directory, run:

```powershell
monkeyc -f monkey.jungle -d vivoactive6 -o bin\SimpleWatchFace.prg -y developer_key
```

The signing key is local-only and excluded from version control.
