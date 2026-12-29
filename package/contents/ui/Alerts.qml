import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

Editor {
    id: page
    title: qsTr("Alerts")
    function degrees(c) { return M.degrees(c,cfg_fahrenheit)+(cfg_fahrenheit ? "°F" : "°C") }
    GridLayout {
        Layout.fillWidth: true
        Layout.margins: K.Units.largeSpacing
        columns: 2
        columnSpacing: K.Units.largeSpacing
        rowSpacing: K.Units.largeSpacing
        Item {}
        C.CheckBox {
            objectName: "notify"
            text: qsTr("Notify me when the CPU gets hot")
            checked: page.cfg_alerts
            onClicked: page.cfg_alerts=checked
        }
        C.Label {
            text: qsTr("Hot threshold:")
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            horizontalAlignment: Text.AlignRight
        }
        RowLayout {
            C.SpinBox {
                id: threshold
                objectName: "threshold"
                Accessible.name: "Hot threshold in degrees "+(page.cfg_fahrenheit?"Fahrenheit":"Celsius")
                Layout.maximumWidth: 260
                from: M.degrees(60,page.cfg_fahrenheit)
                to: M.degrees(100,page.cfg_fahrenheit)
                // Step by a stored Celsius degree so a Fahrenheit increment
                // cannot stick on a rounded boundary.
                stepSize: page.cfg_fahrenheit ? 2 : 1
                editable: true
                value: M.degrees(page.cfg_hot,page.cfg_fahrenheit)
                onValueModified: {
                    page.cfg_hot=M.celsius(value,page.cfg_fahrenheit)
                    value=Qt.binding(()=>M.degrees(page.cfg_hot,page.cfg_fahrenheit))
                }
                C.ToolTip.visible: hovered || visualFocus
                C.ToolTip.text: qsTr("Also controls temperature colors. Edits round to the nearest supported value.")
            }
            C.Label { text: page.cfg_fahrenheit ? "°F" : "°C" }
        }
        Item {}
        C.Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: !page.cfg_alerts ? "Notifications are off. The threshold still sets gauge colors." :
                !page.monitoring ? qsTr("Show Hottest CPU or CPU use / Temperature under Gauges to enable notifications.") :
                "After 6 seconds at "+page.degrees(page.cfg_hot)+" or immediately at "+page.degrees(page.cfg_hot+5)+"."
        }
    }
    NotificationTest { Layout.fillWidth: true; Layout.leftMargin: K.Units.largeSpacing; Layout.rightMargin: K.Units.largeSpacing }
    Item { Layout.fillHeight: true }
}
