import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import org.kde.plasma.plasmoid
import "Model.js" as M

ConfigPage {
    id: page
    title: qsTr("Help")
    property var metadata: Plasmoid?.metaData
    property int expanded: 0
    function degrees(c) {
        return M.degrees(c,cfg_fahrenheit)+(cfg_fahrenheit ? "°F" : "°C")
    }
    readonly property var topics: [
        {
            name: qsTr("Set up your gauges"),
            icon: Qt.resolvedUrl("../icons/tft_gauge.png").toString(),
            body: qsTr("Open <b>Gauges</b> and choose <b>Edit</b> beside a reading. Open the sensor button to search groups. Use the star or press F on a result to save a favorite. Choose <b>Network → Upload / Download</b> for both directions in one slot. Set the interface, colors, decimals and units. Click the gauge to see totals since it started tracking that interface. Totals reset when the gauge reloads. Narrow layouts stack the readings. Use <b>Add gauge</b> for up to six readings, then choose <b>Apply</b> to save. Click a live gauge or press Enter to see the last minute of readings. The chart scales from the lowest to the highest sample.")
        },
        {
            name: qsTr("Move or hide a gauge"),
            icon: "handle-sort-symbolic",
            body: qsTr("Drag the handle on the left, or focus it with <b>Tab</b> and press <b>Up</b> or <b>Down</b>. Select the eye to hide or show a gauge without losing its settings. Keep at least one gauge visible.")
        },
        {
            name: qsTr("Panel and desktop layouts"),
            icon: "view-grid-symbolic",
            body: qsTr("Each copy has its own settings. On the desktop, choose <b>Row</b>, <b>Grid</b> or <b>List</b> under <b>Layout</b>. List includes names and fixed spacing. Choose <b>Layout → Font size</b> for gauges. Small panels show °F, °C and % beside the number. GiB and RPM stay underneath. On a horizontal panel, edit a gauge to set its width. Increase the panel height if names are unavailable. Vertical panels stack gauges automatically. Use <b>Presets</b> to copy settings. Paste into the other widget, review the preview, then choose <b>Load preset</b> and <b>Apply</b>.")
        },
        {
            name: qsTr("CPU temperature and alerts"),
            icon: "notifications-symbolic",
            body: qsTr("Choose °F or °C in <b>Layout</b>. Show <b>Hottest CPU</b> or <b>CPU use / Temperature</b> and enable notifications in <b>Alerts</b>. Your current threshold is <b>%1</b>. Teton Pulse notifies you after 6 seconds at or above that temperature, or immediately at %2. Alerts reset at %3 or below. The threshold also controls gauge colors. Use <b>Send test notification</b> to check delivery. Enable alerts on one copy to avoid duplicate notifications.").arg(degrees(cfg_hot)).arg(degrees(cfg_hot+5)).arg(degrees(cfg_hot-5))
        },
        {
            name: qsTr("Missing readings or notifications"),
            icon: "help-contextual-symbolic",
            body: qsTr("A dash (—) means no reading is available. Check for the sensor in <b>Plasma System Monitor</b>. Fan and SSD identifiers vary by device. In <b>Gauges</b>, choose <b>Edit → Browse sensors</b> to search by device, unit or ID. For <b>Fan speed</b> or <b>Drive temperature</b>, choose a device or select <b>Fastest fan</b> or <b>Hottest drive</b>. Automatic prefers a CPU fan, otherwise the first available reading. Choose <b>Refresh hardware</b> to scan again. Multiple drivers may report the same physical fan. Click a gauge to see the exact KDE ID, raw reading and units. Set Maximum in native units if the sensor has no range. Zero restores automatic scaling. For missing alerts, check that Hottest CPU is visible and desktop notifications are enabled.")
        }
    ]

    C.ScrollView {
        id: scroll
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.margins: K.Units.largeSpacing
        Layout.topMargin: 0
        contentWidth: availableWidth
        contentHeight: column.implicitHeight
        clip: true
        C.ScrollBar.horizontal.policy: C.ScrollBar.AlwaysOff
        function reveal(item) {
            if(!item || !contentItem) return
            const top=item.mapToItem(column,0,0).y
            const bottom=top+Math.min(item.height,availableHeight)
            contentItem.contentY=Math.max(0,Math.min(top,Math.max(contentItem.contentY,bottom-availableHeight)))
        }
        ColumnLayout {
            id: column
            width: scroll.availableWidth
            spacing: 0
            C.Label {
                Layout.bottomMargin: K.Units.largeSpacing
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: qsTr("These topics are available offline.")
            }
            Repeater {
                model: page.topics.length
                delegate: ColumnLayout {
                    id: topic
                    required property int index
                    readonly property var modelData: page.topics[index]
                    readonly property bool opened: page.expanded===index
                    Layout.fillWidth: true
                    spacing: 0
                    K.Separator { Layout.fillWidth: true }
                    C.ItemDelegate {
                        id: button
                        activeFocusOnTab: true
                        objectName: "topic"+topic.index
                        Layout.fillWidth: true
                        Layout.minimumHeight: K.Units.gridUnit*2
                        Accessible.name: topic.modelData.name
                        Accessible.description: topic.opened ? "Collapse topic" : "Expand topic"
                        Accessible.expandable: true
                        Accessible.expanded: topic.opened
                        onActiveFocusChanged: if(activeFocus) Qt.callLater(scroll.reveal,button)
                        onClicked: {
                            page.expanded=topic.opened ? -1 : topic.index
                            Qt.callLater(scroll.reveal,topic)
                        }
                        Keys.onReturnPressed: click()
                        Keys.onEnterPressed: click()
                        contentItem: RowLayout {
                            spacing: K.Units.largeSpacing
                            K.Icon {
                                source: topic.modelData.icon
                                implicitWidth: K.Units.iconSizes.smallMedium
                                implicitHeight: implicitWidth
                            }
                            C.Label {
                                Layout.fillWidth: true
                                text: topic.modelData.name
                                font.weight: topic.opened ? Font.DemiBold : Font.Normal
                                wrapMode: Text.Wrap
                            }
                            K.Icon {
                                source: topic.opened ? "go-down-symbolic" : "go-next-symbolic"
                                implicitWidth: K.Units.iconSizes.small
                                implicitHeight: implicitWidth
                            }
                        }
                    }
                    C.Label {
                        visible: topic.opened
                        Layout.fillWidth: true
                        Layout.leftMargin: button.leftPadding+K.Units.iconSizes.smallMedium+K.Units.largeSpacing
                        Layout.rightMargin: button.rightPadding+K.Units.iconSizes.small
                        Layout.bottomMargin: K.Units.largeSpacing
                        wrapMode: Text.Wrap
                        textFormat: Text.StyledText
                        text: topic.modelData.body
                    }
                }
            }
            K.Separator { Layout.fillWidth: true }
            K.Heading {
                Layout.topMargin: K.Units.largeSpacing*2
                Layout.bottomMargin: K.Units.mediumSpacing
                level: 3
                text: qsTr("Online resources")
            }
            K.UrlButton {
                id: site
                objectName: "website"
                text: qsTr("Teton Pulse website")
                url: page.metadata.website
                onActiveFocusChanged: if(activeFocus) Qt.callLater(scroll.reveal,site)
            }
        }
    }
}
