import QtQuick
import org.kde.kirigami as K
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as Core

ColumnLayout {
    id: configPage
    property string title
    spacing: K.Units.largeSpacing
    K.Heading {
        objectName: "sectionHeading"
        Layout.fillWidth: true
        Layout.leftMargin: K.Units.largeSpacing
        Layout.rightMargin: K.Units.largeSpacing
        Layout.topMargin: K.Units.largeSpacing
        level: 1
        text: configPage.title
        textFormat: Text.PlainText
        Accessible.name: text
    }
    // Each Plasma instance owns a separate configuration group.
    property int placement: Plasmoid?.formFactor ?? Core.Types.Horizontal
    readonly property bool vertical: placement===Core.Types.Vertical
    readonly property bool desktop: !vertical && placement!==Core.Types.Horizontal
    readonly property bool listMode: desktop && cfg_arrangement===2
    property int cfg_arrangement: 1
    property bool cfg_desktopNames: true
    property string cfg_slotsJson: "[]"
    property int cfg_gaugeCount: 3
    property int cfg_hiddenMask: 0
    property bool cfg_showNames: false
    property bool cfg_shortPanel: false
    property int cfg_gap: 10
    property string cfg_widths: "0,0,0,0,0,0"
    property bool cfg_fahrenheit: true
    property bool cfg_alerts: true
    property string cfg_manualWidths: "46,46,46,46,46,46"
    property string cfg_limits: "0,0,0,0,0,0"
    property string cfg_recovery: ""
    property int cfg_gaugeFont: 0
    property string cfg_favorites: "[]"
    property string cfg_recent: "[]"
    property int cfg_hot: 90
}
