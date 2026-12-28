import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import org.kde.plasma.plasmoid
import "Model.js" as M

ConfigPage {
    id: page
    property var metadata: Plasmoid?.metaData
    property int expanded: 0
    function degrees(c) {
        return M.degrees(c,cfg_fahrenheit)+(cfg_fahrenheit ? "°F" : "°C")
    }
    readonly property var topics: [
        {
            name: "Set up your gauges",
            icon: Qt.resolvedUrl("../icons/gauges-symbolic.svg").toString(),
            body: "Open <b>Gauges</b> and choose <b>Edit</b> beside a reading. Pick a sensor, style and color. Use <b>Add gauge</b> for up to six readings, then choose <b>Apply</b> to save."
        },
        {
            name: "Move or hide a gauge",
            icon: "handle-sort-symbolic",
            body: "Drag the handle on the left, or focus it with <b>Tab</b> and press <b>Up</b> or <b>Down</b>. Select the eye to hide or show a gauge without losing its settings. Keep at least one gauge visible."
        },
        {
            name: "Panel and desktop layouts",
            icon: "view-grid-symbolic",
            body: "Each copy has its own settings. On the desktop, choose <b>Row</b>, <b>Grid</b> or <b>List</b> under <b>Layout</b>. List includes names and fixed spacing. On a horizontal panel, edit a gauge to set its width. Increase the panel height if names are unavailable. Vertical panels stack gauges automatically."
        },
        {
            name: "CPU temperature and alerts",
            icon: "notifications-symbolic",
            body: "Choose °F or °C in <b>Layout</b>. Show <b>Hottest CPU</b> and enable notifications in <b>Alerts</b>. Your current threshold is <b>"+degrees(cfg_hot)+"</b>. Onyx notifies you after 6 seconds at or above that temperature, or immediately at "+degrees(cfg_hot+5)+". Alerts reset at "+degrees(cfg_hot-5)+" or below. The threshold also controls gauge colors."
        },
        {
            name: "Missing readings or notifications",
            icon: "help-contextual-symbolic",
            body: "A dash (—) means no reading is available. Check for the sensor in <b>Plasma System Monitor</b>. Fan and SSD identifiers vary by device. In <b>Gauges</b>, choose <b>Custom KDE ID</b> and enter a numeric sensor’s ID. For missing alerts, check that Hottest CPU is visible and desktop notifications are enabled."
        }
    ]

    C.ScrollView {
        id: scroll
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.margins: K.Units.largeSpacing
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
            K.Heading {
                text: "Quick guide"
                level: 2
            }
            C.Label {
                Layout.topMargin: K.Units.smallSpacing
                Layout.bottomMargin: K.Units.largeSpacing
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: "These topics are available offline."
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
                text: "Online resources"
            }
            Flow {
                Layout.fillWidth: true
                spacing: K.Units.largeSpacing*2
                K.UrlButton {
                    id: site
                    objectName: "website"
                    text: "Onyx website"
                    url: page.metadata.website
                    onActiveFocusChanged: if(activeFocus) Qt.callLater(scroll.reveal,site)
                }
                K.UrlButton {
                    id: support
                    objectName: "support"
                    text: "Get support"
                    url: page.metadata.bugReportUrl
                    onActiveFocusChanged: if(activeFocus) Qt.callLater(scroll.reveal,support)
                }
            }
        }
    }
}
