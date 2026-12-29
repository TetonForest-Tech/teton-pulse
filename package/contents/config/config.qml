import org.kde.plasma.configuration
ConfigModel {
    ConfigCategory {
        name: qsTr("Gauges")
        icon: Qt.resolvedUrl("../icons/tft_gauge.png").toString()
        source: "Settings.qml"
    }
    ConfigCategory {
        name: qsTr("Layout")
        icon: "view-grid-symbolic"
        source: "PanelLayout.qml"
    }
    ConfigCategory {
        name: qsTr("Alerts")
        icon: "notifications-symbolic"
        source: "Alerts.qml"
    }
    ConfigCategory {
        name: qsTr("Presets")
        icon: "document-open-symbolic"
        source: "Presets.qml"
    }
    ConfigCategory {
        name: qsTr("Help")
        icon: "help-contents-symbolic"
        source: "Help.qml"
    }
}
