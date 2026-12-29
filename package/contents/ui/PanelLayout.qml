import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

Editor {
    id: page
    title: qsTr("Layout")
    GridLayout {
        Layout.fillWidth: true
        Layout.margins: K.Units.largeSpacing
        columns: 2
        columnSpacing: K.Units.largeSpacing
        rowSpacing: K.Units.largeSpacing
        component Caption: C.Label {
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            horizontalAlignment: Text.AlignRight
        }
        Caption { text: qsTr("Arrangement:"); visible: page.desktop }
        C.ComboBox {
            objectName: "arrangement"
            Accessible.name: qsTr("Arrangement")
            visible: page.desktop
            Layout.fillWidth: true
            Layout.maximumWidth: 260
            model: [qsTr("Row"),qsTr("Grid"),qsTr("List")]
            currentIndex: page.cfg_arrangement
            onActivated: page.cfg_arrangement=currentIndex
        }
        Caption { text: qsTr("Spacing:"); visible: !page.listMode }
        C.ComboBox {
            objectName: "spacing"
            visible: !page.listMode
            Accessible.name: qsTr("Spacing")
            Layout.fillWidth: true
            Layout.maximumWidth: 260
            model: [qsTr("Compact"),qsTr("Normal"),qsTr("Wide")]
            currentIndex: M.gaps.indexOf(M.gapFor(page.cfg_gap))
            onActivated: page.cfg_gap=M.gaps[currentIndex]
        }
        Caption { text: qsTr("Font size:"); visible: !page.listMode }
        C.ComboBox {
            objectName: "gaugeFont"
            visible: !page.listMode
            Accessible.name: qsTr("Font size")
            Layout.fillWidth: true
            Layout.maximumWidth: 260
            model: [qsTr("Automatic"),qsTr("Small"),qsTr("Normal"),qsTr("Large")]
            currentIndex: page.cfg_gaugeFont
            onActivated: page.cfg_gaugeFont=currentIndex
            C.ToolTip.visible: hovered || visualFocus
            C.ToolTip.text: qsTr("Automatic adapts to the gauge size. Long readings shrink to fit.")
        }
        Caption { text: qsTr("Names:"); visible: !page.listMode }
        C.CheckBox {
            objectName: "names"
            text: qsTr("Show under gauges")
            visible: !page.listMode
            enabled: page.desktop || !page.cfg_shortPanel
            checked: page.desktop ? page.cfg_desktopNames : page.cfg_showNames && enabled
            onClicked: {
                if(page.desktop) page.cfg_desktopNames=checked
                else page.cfg_showNames=checked
            }
        }
        Item { visible: !page.desktop && page.cfg_shortPanel }
        C.Label {
            visible: !page.desktop && page.cfg_shortPanel
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: qsTr("Increase the panel height to make room for names.")
            color: K.Theme.disabledTextColor
        }
        Caption { text: qsTr("Temperature:") }
        C.ComboBox {
            objectName: "units"
            Layout.fillWidth: true
            Layout.maximumWidth: 260
            Accessible.name: qsTr("Temperature")
            model: ["°F","°C"]
            currentIndex: page.cfg_fahrenheit ? 0 : 1
            onActivated: page.cfg_fahrenheit=currentIndex===0
        }
    }
    Item { Layout.fillHeight:true }
    C.Button {
        objectName: "defaults"
        Layout.leftMargin: K.Units.largeSpacing
        Layout.bottomMargin: K.Units.largeSpacing
        text: qsTr("Reset to defaults")
        icon.name: "edit-undo-symbolic"
        onClicked: reset.open()
    }
    C.Dialog {
        id: reset
        objectName: "confirmReset"
        anchors.centerIn: parent
        width: Math.min(page.width-2*K.Units.largeSpacing,22*K.Units.gridUnit)
        modal: true
        title: qsTr("Reset to defaults?")
        standardButtons: C.Dialog.Reset | C.Dialog.Cancel
        contentItem: C.Label {
            wrapMode: Text.Wrap
            text: qsTr("Reset all gauges, their order, colors, sizes, layout, favorites, recent choices and alerts? Choose Apply to save the changes.")
        }
        onReset: { page.restoreDefaults(); close() }
    }
}
