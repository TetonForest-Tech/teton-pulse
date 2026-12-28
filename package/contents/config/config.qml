import org.kde.plasma.configuration
ConfigModel {
    ConfigCategory {
        name: "Gauges"
        icon: Qt.resolvedUrl("../icons/tft_gauge.png").toString()
        source: "Settings.qml"
    }
    ConfigCategory {
        name: "Layout"
        icon: "view-grid-symbolic"
        source: "PanelLayout.qml"
    }
    ConfigCategory {
        name: "Alerts"
        icon: "notifications-symbolic"
        source: "Alerts.qml"
    }
    ConfigCategory {
        name: "Help"
        icon: "help-contents-symbolic"
        source: "Help.qml"
    }
}
