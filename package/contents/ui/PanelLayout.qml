import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K

Editor {
    id: page
    K.Heading { level: 3; text: "Panel layout" }
    GridLayout {
        columns: 2
        columnSpacing: K.Units.largeSpacing
        rowSpacing: K.Units.mediumSpacing
        C.Label { text:"Visible gauges" }
        C.SpinBox { from:1; to:6; value:page.cfg_gaugeCount; onValueModified:page.cfg_gaugeCount=value }
        C.Label { text:"Spacing" }
        RowLayout {
            C.SpinBox { from:0; to:100; editable:true; value:page.cfg_gap; onValueModified:page.cfg_gap=value }
            C.Label { text:"px" }
        }
        C.Label { text:"Temperature" }
        C.ComboBox {
            model:["Fahrenheit (°F)","Celsius (°C)"]
            currentIndex:page.cfg_fahrenheit ? 0 : 1
            onActivated:page.cfg_fahrenheit=currentIndex===0
        }
    }
    C.Label {
        Layout.fillWidth:true
        wrapMode:Text.Wrap
        text:"Reducing the count hides the last gauges and keeps their settings. Adjust individual widths under Gauges."
        opacity:0.8
    }
    Item { Layout.fillHeight:true }
    C.Button {
        text:"Restore Onyx Classic…"
        icon.name:"edit-undo"
        onClicked: reset.open()
    }
    C.Dialog {
        id: reset
        anchors.centerIn: parent
        width: Math.min(page.width,380)
        modal:true
        title:"Restore Onyx Classic?"
        standardButtons:C.Dialog.Reset | C.Dialog.Cancel
        contentItem: C.Label {
            wrapMode: Text.Wrap
            text:"This resets all six gauge slots, spacing, units and alerts. Choose Apply to save the changes."
        }
        onReset: { page.restoreClassic(); close() }
    }
}
