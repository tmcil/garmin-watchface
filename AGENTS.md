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
& "C:\Users\Thoma\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.3.1-2026-12-07-7ab200325\bin\monkeyc.bat" -f .\monkey.jungle -d vivoactive6_sim -o .\bin\garminwatchface.prg -y .\developer_key -w
& "C:\Users\Thoma\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.3.1-2026-12-07-7ab200325\bin\monkeydo.bat" .\bin\garminwatchface.prg vivoactive6
```

The first command builds for the simulator product (`vivoactive6_sim`), the same build the VS Code Monkey C extension uses. `-w` shows compiler warnings. Do not use this build for the watch: build the device product `vivoactive6` for deployment, as described in `docs/development/deploy_to_watch.md`.

The `monkeydo.bat` command launches the rebuilt app in the running simulator and remains active while the app is running. If the installed SDK directory changes, use the matching SDK's `bin` directory.

## Deploying to the device

When the user asks to deploy, flash or install the watch face on their watch, follow `docs/development/deploy_to_watch.md` and run `scripts/deploy-to-watch.ps1`.

## Visual verification

After every change, verify the rendered output in the simulator before reporting the work as done:

1. Rebuild and load the watch face using the commands above.
2. Take a screenshot of the vivoactive 6 simulator window using the computer-use tools (the `connect-iq-mcp` server cannot capture the screen on Windows).
3. Compare the screenshot against the user's request and the relevant `docs/core_topics` guidance (layout, clipping, colours, text, and the analogue hands).
4. If the output does not meet the request, change the code, then repeat steps 1 to 3 without waiting for user input. Stop when the output meets the request or when a blocker needs the user (for example, a missing permission, a build error that needs a decision, or an ambiguous requirement).
5. Report the final screenshot result and any remaining differences, and state whether the visual check was completed.
