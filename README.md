<p align="center"><img src="package/contents/icons/tft_gauge.png" alt="" width="84"></p>

<h1 align="center">Teton Pulse</h1>

<p align="center">A customizable system monitor for your KDE Plasma 6 panel and desktop.</p>

<p align="center"><b>1.0.0</b> &nbsp; · &nbsp; Linux &nbsp; · &nbsp; <a href="LICENSE">GPL-3.0-or-later</a></p>

<p align="center"><img src="web/teton-pulse-assets/row.png" width="590" alt="CPU load, memory use, hottest CPU and fan speed displayed in a row"></p>

Choose one to six readings, give each a color and display style, and drag them into order. Keep a few gauges on your panel and put a more detailed view on your desktop. Each instance stores its own settings.

| Grid | List |
| --- | --- |
| ![Grid of four gauges](web/teton-pulse-assets/grid.png) | ![Sensor names, horizontal bars and values](web/teton-pulse-assets/list.png) |

## Screenshots

| Panel | Desktop |
| --- | --- |
| ![Teton Pulse gauges on a Plasma panel](web/teton-pulse-assets/panel_preview.png) | ![Teton Pulse on the Plasma desktop](web/teton-pulse-assets/desktop_preview.png) |

| Gauges settings | Expanded gauge settings |
| --- | --- |
| ![Teton Pulse gauges settings window](web/teton-pulse-assets/teton-pulse-gauges.png) | ![Teton Pulse expanded gauge settings window](web/teton-pulse-assets/teton-pulse-settings-expanded.png) |

| Help | About |
| --- | --- |
| ![Teton Pulse Help window](web/teton-pulse-assets/teton-pulse-help.png) | ![Teton Pulse About window](web/teton-pulse-assets/teton-pulse-about.png) |

## Install

You need KDE Plasma 6 with Qt 6.8 or later, KDE System Monitor sensors and Plasma 5 Support for Plasma 6. Notifications use `/usr/bin/notify-send`. Available sensors depend on your hardware and drivers.

### Install from the KDE Store

View [Teton Pulse in the KDE Store](https://www.opendesktop.org/p/2385719/).

Right-click the desktop and choose **Add Widgets → Get New Widgets → Download New Plasma Widgets**. Search for **Teton Pulse** and install it. Then find it in Add Widgets and place it on your panel or desktop.

### Install from a local file

Download `Teton-Pulse.plasmoid` from the [GitHub release](https://github.com/TetonForest-Tech/teton-pulse/releases/tag/v1.0.0). Open **Add Widgets → Get New Widgets → Install Widget From Local File** and select it. To install from the source directory, run

```sh
kpackagetool6 -t Plasma/Applet -i ./package
```

Find **Teton Pulse** in Add Widgets and drag it to the desktop or panel. Right-click it to open the settings. Use **Apply** to save changes before switching pages.

## Grouped sensors and paired readings

Open **Gauges → Edit** and select the current sensor name. Expand a group or search across groups. Star a reading with the mouse or press F on a focused result. Favorites and the five most recent selections belong to this widget. **Browse sensors** still opens the raw KDE catalog.

Choose **Network → Upload / Download**. The up arrow is outgoing traffic and the down arrow is incoming traffic. Choose all interfaces or a detected adapter, decimal bytes or bits per second, zero to three decimal places and independent colors. Display both rates stacked, side by side or beside a dual history graph. Narrow cells stack automatically. Click the gauge to see totals in bytes since this gauge began tracking the interface. Counts use KDE counter differences and restart when the gauge reloads or changes interfaces.

Storage read/write, CPU use/temperature, memory used/total, battery charge/time and GPU use/temperature each use one slot. Network and disk graphs share a scale between channels. Different quantities scale independently. The CPU pair uses the same maximum temperature and notification rules as Hottest CPU. Time remaining requires the Plasma battery model and a discharge estimate. Missing readings show a dash.

## Fans and drives

In **Gauges → Edit**, choose **Fan speed** or **Drive temperature** and select a **Device**. Automatic prefers a CPU fan or the first available reading. Fastest fan and Hottest drive follow the highest available reading. Multiple drivers can describe the same physical fan. A stopped fan can report zero RPM.

Choose **Refresh hardware** to rescan. A missing pin stays assigned until you choose another device. Click a gauge to inspect the current source, raw reading and units. The hardware maximum, when reported, scales a fan unless overridden. It is not a speed limit. Hottest drive compares primary drive temperatures exposed by KDE, including NVMe composite readings. Individual component temperatures remain accessible through Browse sensors.

Existing Dell fan and SSD slots retain their original KDE IDs. Newly pinned NVMe devices use a local fingerprint of the model and serial or WWID when readable. Other pins follow KDE IDs, which can change or be reused after hardware changes. For enriched labels, persistent NVMe identification and fallback fan ranges, the widget optionally runs a fixed read-only Python 3 probe of Linux sysfs. Raw serials stay inside the probe. Presets can contain fingerprints or device IDs. No data is sent online. Hardware and driver coverage varies.

## Inspect a reading

Click a gauge or focus it and press Enter to see its last minute of samples and open Plasma System Monitor. History stays in memory. The trend scales to the observed minimum and maximum. Each widget runs its own alerts, so enable them on just one copy if you prefer a single notification.

## Make it yours

- **Gauges** — Pick a sensor, style and color. Drag the handle to reorder, or focus it and press Up or Down. The eye hides a gauge without deleting its settings.
- **Browse sensors** — Search KDE readings by device, ID or unit. Battery power is the reported charge or discharge rate. Hardware varies. Select an exact ID to pin a device. The automatic choices use the first matching device, preferring a battery or CPU fan. A missing range leaves the number visible. Set Maximum in raw sensor units to override the scale, or enter zero for automatic.
- **Presets** — Start with Essentials, Laptop or Workstation. Copy settings and paste into another instance or a text file. Review the visible readings before loading and applying. Check device IDs before sharing. If a setting fails validation, copy it for recovery before confirming a reset in Layout.
- **Layout** — Choose spacing, gauge font size and temperature units. Automatic adapts to the available space. Small panels keep percentages and temperatures on one line. Switch between Row, Grid and List on the desktop. Vertical panels stack automatically.
- **Alerts** — Keep Hottest CPU or CPU use / Temperature visible to receive warnings. At the default threshold, Teton Pulse checks every two seconds and notifies you after six seconds at or above 90°C (194°F), or on a sample at 95°C (203°F) or higher. Cooling to 85°C (185°F) re-arms the alert.
- **Help** — Read the offline guide for setup, keyboard controls and troubleshooting. A dash indicates a missing reading.

<details>
<summary>See the gauge editor</summary>

![The gauge editor, showing memory settings and the live preview](settings-preview.png)
</details>

## Updates and removal

For a store installation, check Discover or **Get New Widgets** for updates. For a local installation, download the newer package and run `kpackagetool6 -t Plasma/Applet -u ./Teton-Pulse.plasmoid`. From the source directory, use `kpackagetool6 -t Plasma/Applet -u ./package`. If Plasma still shows the old version, log out and back in. The original identifier is retained to preserve existing settings. To uninstall, remove the widget from your panel or desktop and run `kpackagetool6 -t Plasma/Applet -r tech.tetonforest.onyx`.

## Test and package

```sh
node tests/model.cjs
python3 tests/package.py
python3 build.py
```

Use a dedicated dist directory. Each build replaces its previous contents. The build creates a standalone product page with the widget and matching source package in `dist/`. Open `dist/teton-pulse.html` to preview it offline. The build does not publish anything.

The UI tests in `tests/qml` use the Qt 6 Quick Test runner, KDE components and a local sensor session. Run them from a temporary directory to keep the screenshots separate.

```sh
tests="$PWD/tests/qml"
out=$(mktemp -d)
(cd "$out" && QT_SCALE_FACTOR=1 QT_QUICK_BACKEND=software qmltestrunner -input "$tests")
```

## Credits

Published by [Chris Fairfield](https://github.com/cfairfield) for **Teton Forest Technologies, LLC**. See the [change history](CHANGELOG.md) and [license](LICENSE).
