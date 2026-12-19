# Garmin Watch Face Agent Guide

- This repository is concerned with the development of a garmin watch face using
  the connect-iq API. Specifically for the "vivoactive 6" model.
- For the API Documentation, see https://developer.garmin.com/connect-iq/api-docs/Toybox/Activity.html
- The development language is "Monkey C". Review docs/monkeyc/* to understand how to write in this language
- Before each implementation, review relevant instruction files in docs/core_topics
- After each implementation, review docs/development and assess the debuggability and whether new unit-test should be included

## Simulator refresh

After every configuration change (including changes to resources, layouts, the manifest, or project configuration), rebuild the watch face and load it into the vivoactive 6 simulator. Run these PowerShell commands from the repository root:

```powershell
& "C:\Users\Thoma\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.3.1-2026-12-07-7ab200325\bin\monkeyc.bat" -f .\monkey.jungle -d vivoactive6 -o .\bin\garminwatchface.prg -y .\developer_key
& "C:\Users\Thoma\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.3.1-2026-12-07-7ab200325\bin\monkeydo.bat" .\bin\garminwatchface.prg vivoactive6
```

The `monkeydo.bat` command launches the rebuilt app in the running simulator and remains active while the app is running. If the installed SDK directory changes, use the matching SDK's `bin` directory.
