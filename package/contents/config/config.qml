import org.kde.plasma.configuration
ConfigModel {
    ConfigCategory {
        name: "Gauges"
        icon: "utilities-system-monitor"
        source: "Settings.qml"
    }
    ConfigCategory {
        name: "Layout"
        icon: "view-grid"
        source: "PanelLayout.qml"
    }
    ConfigCategory {
        name: "Alerts"
        icon: "preferences-desktop-notification"
        source: "Alerts.qml"
    }
    ConfigCategory {
        name: "Support"
        icon: "love"
        source: "SupportOnyx.qml"
    }
}
