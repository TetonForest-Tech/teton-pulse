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
            sections: [
                {numbered: true, lines: [
                    qsTr("Open <b>Gauges</b> and choose <b>Edit</b> beside a reading."),
                    qsTr("Select the sensor button to browse or search the sensor groups."),
                    qsTr("Use <b>Add gauge</b> for up to six readings, then choose <b>Apply</b> to save.")
                ]},
                {heading: qsTr("Save a favorite"), lines: [
                    qsTr("Select the star beside a sensor, or highlight the sensor and press <b>F</b>.")
                ]}
            ]
        },
        {
            name: qsTr("Move or hide a gauge"),
            icon: "handle-sort-symbolic",
            sections: [
                {heading: qsTr("Reorder gauges"), lines: [
                    qsTr("Drag the handle on the left, or focus it with <b>Tab</b> and press <b>Up</b> or <b>Down</b>.")
                ]},
                {heading: qsTr("Change which gauges are visible"), lines: [
                    qsTr("Select the eye to hide or show a gauge. Hidden gauges keep their settings. Keep at least one gauge visible.")
                ]}
            ]
        },
        {
            name: qsTr("Paired readings and history"),
            icon: "view-statistics-symbolic",
            sections: [
                {heading: qsTr("Track both network directions"), lines: [
                    qsTr("Choose <b>Network → Upload / Download</b> to see both directions in one gauge. Set the interface, colors, decimals and units."),
                    qsTr("Narrow layouts stack the readings. Click the gauge to see traffic totals for the selected interface. Totals reset when the gauge reloads.")
                ]},
                {heading: qsTr("See recent readings"), lines: [
                    qsTr("Click a live gauge, or focus it and press <b>Enter</b>, to see the last minute of readings. The chart scales from the lowest to the highest sample.")
                ]}
            ]
        },
        {
            name: qsTr("Panel and desktop layouts"),
            icon: "view-grid-symbolic",
            sections: [
                {heading: qsTr("Desktop"), lines: [
                    qsTr("Choose <b>Row</b>, <b>Grid</b> or <b>List</b> under <b>Layout</b>. List includes names and fixed spacing.")
                ]},
                {heading: qsTr("Panels"), lines: [
                    qsTr("On a horizontal panel, edit a gauge to set its width. Increase the panel height to make room for names. Vertical panels stack gauges automatically."),
                    qsTr("Use <b>Layout → Font size</b> to adjust the readings. Small panels put °F, °C and % beside the number. GiB and RPM stay underneath.")
                ]},
                {heading: qsTr("Copy settings to another widget"), lines: [
                    qsTr("Each copy has its own settings. Use <b>Presets</b> to copy them into another widget. Review the preview, then choose <b>Load preset</b> and <b>Apply</b>.")
                ]}
            ]
        },
        {
            name: qsTr("CPU temperature and alerts"),
            icon: "notifications-symbolic",
            sections: [
                {heading: qsTr("Turn on alerts"), lines: [
                    qsTr("Show <b>Hottest CPU</b> or <b>CPU use / Temperature</b>, then enable notifications in <b>Alerts</b>. Choose °F or °C in <b>Layout</b>."),
                    qsTr("Use <b>Send test notification</b> to check delivery. Enable alerts on one copy to avoid duplicates.")
                ]},
                {heading: qsTr("When alerts fire"), lines: [
                    qsTr("Your current threshold is <b>%1</b>. Teton Pulse notifies you after 6 seconds at or above that temperature, or immediately at <b>%2</b>.").arg(degrees(cfg_hot)).arg(degrees(cfg_hot+5)),
                    qsTr("Alerts reset at <b>%1</b> or below. The threshold also controls temperature gauge colors.").arg(degrees(cfg_hot-5))
                ]}
            ]
        },
        {
            name: qsTr("Fan and drive sensors"),
            icon: "drive-harddisk-symbolic",
            sections: [
                {heading: qsTr("Choose a device"), lines: [
                    qsTr("Edit a <b>Fan speed</b> or <b>Drive temperature</b> gauge to select a device, <b>Fastest fan</b> or <b>Hottest drive</b>. Automatic fan selection prefers a CPU fan, then uses the first available reading.")
                ]},
                {heading: qsTr("Refresh the device list"), lines: [
                    qsTr("Choose <b>Refresh hardware</b> to scan again. Fan and drive sensor IDs vary by device. Multiple drivers can report the same physical fan.")
                ]}
            ]
        },
        {
            name: qsTr("Missing readings or notifications"),
            icon: "help-contextual-symbolic",
            sections: [
                {heading: qsTr("A gauge shows a dash"), lines: [
                    qsTr("A dash means the reading is unavailable. Check for the sensor in <b>Plasma System Monitor</b>, or use <b>Gauges → Edit → Browse sensors</b> to search by device, unit or ID.")
                ]},
                {heading: qsTr("A gauge needs a range"), lines: [
                    qsTr("Click the gauge to see the KDE sensor ID, raw reading and unit. If the sensor has no range, set <b>Maximum</b> in that unit. Zero restores automatic scaling.")
                ]},
                {heading: qsTr("An alert is missing"), lines: [
                    qsTr("Keep <b>Hottest CPU</b> or <b>CPU use / Temperature</b> visible and check that desktop notifications are enabled.")
                ]}
            ]
        }
    ]

    C.ScrollView {
        id: scroll
        objectName: "helpScroll"
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.margins: K.Units.largeSpacing
        Layout.topMargin: 0
        contentWidth: availableWidth
        contentHeight: column.implicitHeight
        clip: true
        C.ScrollBar.horizontal.policy: C.ScrollBar.AlwaysOff
        property Item focusedControl
        onAvailableHeightChanged: Qt.callLater(revealFocused)
        onContentHeightChanged: Qt.callLater(revealFocused)
        function trackFocus(item) {
            if (item.activeFocus) {
                focusedControl = item
                Qt.callLater(revealFocused)
            }
        }
        function revealFocused() {
            if (focusedControl?.activeFocus) reveal(focusedControl)
        }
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
                        Accessible.description: topic.opened ? qsTr("Collapse topic") : qsTr("Expand topic")
                        Accessible.expandable: true
                        Accessible.expanded: topic.opened
                        onActiveFocusChanged: scroll.trackFocus(button)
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
                    ColumnLayout {
                        visible: topic.opened
                        Layout.fillWidth: true
                        Layout.leftMargin: button.leftPadding+K.Units.iconSizes.smallMedium+K.Units.largeSpacing
                        Layout.rightMargin: button.rightPadding
                        Layout.bottomMargin: K.Units.largeSpacing
                        spacing: K.Units.largeSpacing

                        Repeater {
                            model: topic.opened ? topic.modelData.sections : []
                            delegate: ColumnLayout {
                                id: section
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: K.Units.smallSpacing

                                K.Heading {
                                    Layout.fillWidth: true
                                    visible: text.length > 0
                                    level: 4
                                    wrapMode: Text.Wrap
                                    text: section.modelData.heading ?? ""
                                }
                                Repeater {
                                    model: section.modelData.lines
                                    delegate: RowLayout {
                                        id: line
                                        required property int index
                                        required property string modelData
                                        Layout.fillWidth: true
                                        spacing: K.Units.smallSpacing

                                        C.Label {
                                            visible: section.modelData.numbered === true
                                            Layout.alignment: Qt.AlignTop
                                            text: qsTr("%1.").arg(line.index + 1)
                                        }
                                        C.Label {
                                            Layout.fillWidth: true
                                            wrapMode: Text.Wrap
                                            textFormat: Text.StyledText
                                            text: line.modelData
                                        }
                                    }
                                }
                            }
                        }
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
                onActiveFocusChanged: scroll.trackFocus(site)
            }
        }
    }
}
