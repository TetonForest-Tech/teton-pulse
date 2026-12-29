# Teton Pulse change history

## Unreleased

- Organized Help into numbered setup steps and short sections for layouts, alerts and troubleshooting.

## 1.0.0

- First stable release for KDE Plasma 6. Upgrading from 0.10.0 keeps the existing widget ID and per-widget settings.
- Centered the CPU and GPU usage and temperature readings and applied the selected color to each reading.
- Kept keyboard focus and selection in the sensor picker when opening or closing a group and when adding or removing a favorite.
- Added regression coverage for paired readings and keyboard navigation in the grouped sensor picker.

## 0.10.0 · Local testing

- Grouped sensors by type and added search, favorites and recent choices.
- Added combined upload and download with per-interface selection, independent colors, automatic unit scaling, precision, stacked and horizontal displays, dual history and gauge-session totals.
- Added five more paired gauges, GPU memory and time remaining. Existing slots retain their IDs and settings.

## 0.9.3 · Local testing

- Kept the sensor picker open while typing or pausing. Select a result explicitly by clicking it or pressing Enter.

## 0.9.2 · Local testing

- Added device selection, automatic discovery, fastest fan and hottest drive, missing-device guidance and hardware refresh.
- Added NVMe labels and persistent pins where supported, fan range discovery and exact source and raw units in gauge details.
- Kept older sensor assignments, colors, sizes, font choices and CPU alerts intact.

## 0.9.1 · Local testing

- Restored larger gauge numbers on compact panels. Temperature and percentage units appear inline while GiB and RPM stay underneath.
- Added Automatic, Small, Normal and Large font choices under Layout, with fitting for long readings and compatibility with previous presets.

## 0.9.0 · Local testing

- Isolated CPU alert timing for each widget. Added a test notification and a check for notify-send.
- Unified gauge rendering and range handling, improved text contrast and added keyboard-accessible one-minute trends.
- Added hardware search, automatic fan, drive, GPU and battery choices, disk activity and adjustable ranges.
- Added copyable presets with a preview, validation, recovery backups, remembered widths and undo for removal.
- Updated offline help and local upgrade instructions. Built deterministic archives from a clean staging directory.

## 0.2.0 · Local testing

- Introduced the Teton Pulse name and Teton Forest logo. Kept the original Plasma identifier for upgrades.
- Added a live preview, inline editing, keyboard reordering and individual visibility controls.
- Added desktop Row, Grid and List views and independent settings per widget.
- Added Fahrenheit and Celsius controls, configurable CPU alerts and offline help.

## 0.1.x · Early builds

- Introduced six gauge styles, configurable spacing and panel sizing.
- Improved memory and fan readings with stacked units and grouped digits.
