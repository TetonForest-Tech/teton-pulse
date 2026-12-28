import QtQuick.Layouts

ColumnLayout {
    property string title
    property string cfg_slotsJson: "[]"
    property int cfg_gaugeCount: 3
    property int cfg_hiddenMask: 0
    property bool cfg_showNames: false
    property bool cfg_shortPanel: false
    property int cfg_gap: 10
    property string cfg_widths: "0,0,0,0,0,0"
    property bool cfg_fahrenheit: true
    property bool cfg_alerts: true
    property int cfg_hot: 90
}
