# Deploying to the vivoactive 6

When the user asks to deploy, flash, sideload or install the watch face on their device,
run `scripts/deploy-to-watch.ps1` from the repository root. Do not try to copy the file
with `Copy-Item` or a drive letter: the watch appears under "This PC" over MTP, so it has no
drive letter.

## Before running

1. Build the device file, so `bin\garminwatchface.prg` is current. Use the device product, not the simulator product:
   ```powershell
   & "C:\Users\Thoma\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.3.1-2026-12-07-7ab200325\bin\monkeyc.bat" -f .\monkey.jungle -d vivoactive6 -o .\bin\garminwatchface.prg -y .\developer_key
   ```
2. Confirm the watch is connected by USB and unlocked. The script reports if it cannot find it.

## Running

```powershell
.\scripts\deploy-to-watch.ps1
```

The script copies the file into `Internal Storage\GARMIN\APPS` on the watch, then lists the folder
to confirm. If it reports that the APPS folder is missing, create it on the watch in File Explorer
under `Internal Storage\GARMIN`, then run the script again.

## Notes

- The copy is asynchronous. The script waits briefly and checks, but if the check fails, wait a
  few seconds and look at the watch's APPS folder before unplugging.
- Eject the watch safely from Windows before unplugging it.
- The watch face appears in the watch face list on the device after the copy. This has not yet
  been confirmed on the vivoactive 6, so report what you see on the watch if it does not appear.
