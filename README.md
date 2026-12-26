# Oud en Nieuw - watch face for Forerunner 265 / 265S

| Step goal | On your watch |
|---|---|
| 0-45 % | nine oliebollen, one per 5 % |
| 45-68 % | krenten, one oliebol at a time |
| 70 % | poedersuiker |
| 72-98 % | the champagne glass fills |
| 100 % | fireworks |

The first hour of 1 January always has fireworks, because steps reset at midnight.

## Put it on your watch

1. Install Garmin's Connect IQ SDK Manager (developer.garmin.com/connect-iq/sdk). Sign in, then download the latest SDK and the Forerunner 265 device files.
2. In VS Code, install the "Monkey C" extension from Garmin.
3. Open this folder. Press Ctrl+Shift+P and run "Monkey C: Generate a Developer Key" (only needed once).
4. Press Ctrl+Shift+P, run "Monkey C: Build for Device" and pick fr265 (or fr265s).
5. Connect the watch by USB and copy the .prg file to GARMIN/Apps.
6. Unplug, then choose "Oud en Nieuw" in the watch face list on the watch.

To try it without the watch, press Ctrl+F5 for the simulator.
The thresholds are in `drawOliebollen` and `drawChampagne` in `source/OudEnNieuwView.mc`.
