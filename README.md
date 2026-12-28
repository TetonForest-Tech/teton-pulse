# Teton Pulse

**Publisher** · [Chris Fairfield](https://github.com/cfairfield) · Teton Forest Technologies  
**0.2.0** · Local testing build for KDE Plasma 6

![Three live gauges showing CPU use, used memory and the maximum CPU temperature](preview.png)

Right-click Teton Pulse and open its settings. Select Apply before switching pages to keep edits.

- **Gauges** — Click a live reading or select Edit. Change the sensor, style, color or width. Drag the handle or focus it and use Up and Down to move a gauge. The eye toggles visibility. Add gauge retrieves the next saved slot.
- **Layout** — Choose Compact (5 px), Normal (10 px) or Wide (15 px) and °F or °C. Existing spacing maps to the nearest choice. Toggle names when there is room. Reset to defaults requires confirmation and Apply.
- **Alerts** — Change the threshold in your preferred unit. It also controls temperature colors. Teton Pulse stores the value in whole degrees Celsius.
- **Help** — Expand any topic to read it offline. The two website links open in your browser only when selected.
- **About** — Plasma displays the publisher information and website and support links.

## Desktop and panel copies

Add a separate Teton Pulse widget to the desktop to keep your existing panel setup. Each instance stores its own sensors, order, visibility, colors, alert settings and layout. The desktop defaults to Grid with names enabled. Row places every gauge on one line. List displays the name, bar and value together, so it temporarily hides the spacing, names and style controls. Changing arrangements preserves those choices. Resize the desktop widget to adjust gauge size.

The panel defaults to names off. Horizontal panels allow individual widths. Vertical panels stack gauges and fit them to the panel width. When the panel is too short to display names the preference is preserved until it fits again.

## Local installation

From the repository directory run `kpackagetool6 -t Plasma/Applet -i ./package`. For local upgrades use `kpackagetool6 -t Plasma/Applet -u ./package`. Log out and back in if Plasma caches the old code. To uninstall remove the panel widget and run `kpackagetool6 -t Plasma/Applet -r tech.tetonforest.onyx`.

Requires KDE System Monitor sensors, Plasma 5 support's executable engine for Plasma 6 and /usr/bin/notify-send for notifications. Dell fan and NVMe IDs vary by machine. For other hardware, choose Custom KDE ID and supply a numeric sensor. Missing readings show a dash. History stores up to 30 samples in memory. On horizontal panels, each gauge fills the available panel height. Under Size, Fit to panel height makes the selected gauge square. Uncheck it for a fixed width of 20–320 logical pixels. The settings preview uses enlarged readings. Vertical panels use square gauges. Network charts use a 10 MiB/s fallback scale when KDE supplies no maximum.

## CPU alerts

With Hottest CPU visible, Teton Pulse checks every two seconds. The default hot threshold is 90°C (194°F). It sends a notification after six seconds at or above that level or on a sample at least 5°C hotter. A reading 5°C below the threshold resets the alert. Temperature colors are automatic. Other sensors do not trigger notifications. Disable alerts in either Teton Pulse or a second temperature widget to avoid duplicate notifications.

This build uses local KDE sensors. It does not modify CPU profiles or fan controls. It is a display aid, not a hardware safety mechanism.

Licensed under GPL-3.0-or-later.


## Local checks

Run `node tests/model.cjs` and `python3 tests/package.py`. The Qt Quick tests in `tests/qml` use the Qt 6 Quick Test runner with KDE components, a local KSystemStats session and a Qt Quick display. Run the following from the repository root to keep screenshots in a temporary directory.

```sh
tests="$PWD/tests/qml"
out=$(mktemp -d)
(cd "$out" && QT_SCALE_FACTOR=1 QT_QUICK_BACKEND=software qmltestrunner -input "$tests")
```

Use the Qt 6 runner installed by your distribution. Repeat with scale factor 1.5 and the other Breeze color scheme. The long-value test substitutes fixed strings solely to exercise text layout.
