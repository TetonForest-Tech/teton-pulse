import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

Editor {
    id: page
    selectable: true
    RowLayout {
        Layout.fillWidth: true
        K.Heading { text: "Edit gauge"; level: 3 }
        Item { Layout.fillWidth: true }
        C.Button {
            text: "Add gauge"
            icon.name: "list-add"
            enabled: page.cfg_gaugeCount<6
            onClicked: { page.cfg_gaugeCount++; page.current=page.cfg_gaugeCount-1 }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        C.ComboBox {
            Layout.fillWidth: true
            Layout.minimumWidth: 80
            model: page.specs.slice(0,page.cfg_gaugeCount).map((s,i)=>(i+1)+"   "+M.names[s[0]])
            currentIndex: page.current
            onActivated: page.current=currentIndex
        }
        C.ToolButton {
            icon.name: "go-previous"
            text: "Move left"
            display: C.AbstractButton.IconOnly
            C.ToolTip.text: text
            C.ToolTip.visible: hovered
            enabled: page.current>0
            onClicked: page.move(-1)
        }
        C.ToolButton {
            icon.name: "go-next"
            text: "Move right"
            display: C.AbstractButton.IconOnly
            C.ToolTip.text: text
            C.ToolTip.visible: hovered
            enabled: page.current+1<page.cfg_gaugeCount
            onClicked: page.move(1)
        }
        C.ToolButton {
            icon.name: "list-remove"
            text: "Hide selected gauge"
            display: C.AbstractButton.IconOnly
            C.ToolTip.text: text
            C.ToolTip.visible: hovered
            enabled: page.cfg_gaugeCount>1
            onClicked: {
                page.move(page.cfg_gaugeCount-1-page.current)
                page.cfg_gaugeCount--
            }
        }
    }
    C.ScrollView {
        id: body
        Layout.fillWidth: true
        Layout.fillHeight: true
        contentWidth: availableWidth
        clip: true
        GridLayout {
            width: body.availableWidth
            columns: 2
            columnSpacing: K.Units.largeSpacing
            rowSpacing: K.Units.mediumSpacing
            C.Label { text: "Sensor" }
            C.ComboBox {
                Layout.fillWidth: true
                model: M.names
                currentIndex: page.chosen[0]
                onActivated: page.update(0,currentIndex)
            }
            C.Label { text: "KDE ID"; visible: page.chosen[0]===11 }
            C.TextField {
                Layout.fillWidth: true
                visible: page.chosen[0]===11
                text: page.chosen[3]
                placeholderText: "cpu/all/usage"
                onTextEdited: page.update(3,text)
            }
            C.Label { text: "Style" }
            C.ComboBox {
                Layout.fillWidth: true
                model: M.styles
                currentIndex: page.chosen[1]
                onActivated: page.update(1,currentIndex)
            }
            C.Label { text: "Color" }
            RowLayout {
                visible: ![2,10].includes(page.chosen[0])
                Layout.fillWidth: true
                Rectangle { width: 16; height: 16; radius: 8; color: M.colors[page.chosen[2]] }
                C.ComboBox {
                    Layout.fillWidth: true
                    model: ["Sky","Blue","Green","Violet","Amber","Teal","Rose"]
                    currentIndex: page.chosen[2]
                    onActivated: page.update(2,currentIndex)
                }
            }
            C.Label { visible: [2,10].includes(page.chosen[0]); text: "Automatic by temperature" }
            C.Label { text: "Width" }
            C.CheckBox {
                text: "Match panel height"
                checked: page.selectedWidth===0
                onClicked: page.setWidth(checked ? 0 : 46)
            }
            Item { visible: page.selectedWidth>0 }
            RowLayout {
                visible: page.selectedWidth>0
                C.SpinBox {
                    from: 20; to: 320; editable: true
                    value: page.selectedWidth || 46
                    onValueModified: page.setWidth(value)
                }
                C.Label { text:"px" }
            }
        }
    }
}
