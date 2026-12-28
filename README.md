# Onyx System Monitor

**Publisher** · [Chris Fairfield](https://github.com/cfairfield) · Teton Forest Technologies  
**0.2.0** · Local testing build for KDE Plasma 6

![Three live gauges showing CPU use, used memory and the maximum CPU temperature](preview.png)

Right-click Onyx and open its settings. Select Apply before switching pages to keep edits.

- **Gauges** — Click a live reading or select Edit. Change the sensor, style, color or width. Drag the handle or focus it and use Up and Down to move a gauge. The eye toggles visibility. Add gauge retrieves the next saved slot.
- **Layout** — Choose Compact (5 px), Normal (10 px) or Wide (15 px) and °F or °C. Existing spacing maps to the nearest choice. Toggle names when there is room. Reset to defaults requires confirmation and Apply.
- **Alerts** — Change the threshold in your preferred unit. It also controls temperature colors. Onyx stores the value in whole degrees Celsius.
- **About** — Plasma displays the publisher information and website and support links.

## Local installation

From the repository directory run `kpackagetool6 -t Plasma/Applet -i ./package`. For upgrades bump the metadata version and use `-u` instead of `-i`. Log out and back in if Plasma caches the old code. To uninstall remove the panel widget and run `kpackagetool6 -t Plasma/Applet -r tech.tetonforest.onyx`.

Requires KDE System Monitor sensors, Plasma 5 support's executable engine for Plasma 6 and /usr/bin/notify-send for notifications. Dell fan and NVMe IDs vary by machine. For other hardware, choose Custom KDE ID and supply a numeric sensor. Missing readings show a dash. History stores up to 30 samples in memory. On horizontal panels, each gauge fills the available panel height. Under Width, Fit to panel height makes the selected gauge square. Uncheck it for a fixed width of 20–320 logical pixels. The settings preview uses enlarged readings. Vertical panels use square gauges. Network charts use a 10 MiB/s fallback scale when KDE supplies no maximum.

## CPU alerts

With Hottest CPU visible, Onyx checks every two seconds. The default hot threshold is 90°C (194°F). It sends a notification after six seconds at or above that level or on a sample at least 5°C hotter. A reading 5°C below the threshold resets the alert. Temperature colors are automatic. Other sensors do not trigger notifications. Disable alerts in either Onyx or a second temperature widget to avoid duplicate notifications.

This build uses local KDE sensors. It does not modify CPU profiles or fan controls. It is a display aid, not a hardware safety mechanism.

Licensed under GPL-3.0-or-later.
