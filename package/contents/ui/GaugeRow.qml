import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

Item {
    id: row
    required property var editor
    required property Item viewport
    required property int position
    readonly property var spec: editor.specs[position]
    readonly property bool opened: editor.current===position
    readonly property bool shown: editor.shown.includes(position)
    readonly property bool protectedRow: shown && editor.shown.length===1
    readonly property bool thermal: spec[0]===2 || spec[0]===10
    readonly property string sensorName: M.names[spec[0]]
    readonly property int savedWidth: Number(editor.cfg_widths.split(",")[position]) || 0
    readonly property string moveHint: "Move "+sensorName+". Drag or use Up and Down."
    implicitHeight: body.implicitHeight+K.Units.mediumSpacing
    function focusControl(edit) { (edit ? editButton : handle).forceActiveFocus(Qt.TabFocusReason) }
    function shift(delta) {
        const to=position+delta
        if(to<0 || to>=editor.cfg_gaugeCount) return
        editor.move(position,to)
        editor.focusRow(to)
    }
    Rectangle {
        anchors.fill: parent
        radius: K.Units.cornerRadius
        visible: row.opened || row.editor.dragFrom===row.position
        color: Qt.alpha(K.Theme.highlightColor,0.08)
    }
    K.Separator { anchors.bottom: parent.bottom; width: parent.width }
    Rectangle {
        visible: row.editor.dragTo===row.position
        width: parent.width
        height: 2
        y: row.editor.dragFrom<row.position ? parent.height-height : 0
        color: K.Theme.highlightColor
    }
    ColumnLayout {
        id: body
        anchors.centerIn: parent
        width: parent.width-2*K.Units.smallSpacing
        spacing: K.Units.smallSpacing
        RowLayout {
            Layout.fillWidth: true
            spacing: K.Units.mediumSpacing
            C.ToolButton {
                id: handle
                objectName: "move"+row.position
                icon.name: "handle-sort-symbolic"
                text: row.moveHint
                display: C.AbstractButton.IconOnly
                Accessible.name: text
                C.ToolTip.text: text
                C.ToolTip.visible: (hovered || visualFocus) && !mouse.pressed
                Keys.onUpPressed: row.shift(-1)
                Keys.onDownPressed: row.shift(1)
                Keys.onEscapePressed: row.editor.finishDrag(false)
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    preventStealing: true
                    onPressed: function(event) {
                        handle.forceActiveFocus()
                        row.editor.dragFrom=row.position
                        row.editor.dragAt(mapToItem(row.viewport,event.x,event.y).y)
                    }
                    onPositionChanged: function(event) {
                        if(pressed && row.editor.dragFrom>=0)
                            row.editor.dragAt(mapToItem(row.viewport,event.x,event.y).y)
                    }
                    onReleased: row.editor.finishDrag(true)
                    onCanceled: row.editor.finishDrag(false)
                }
            }
            Rectangle {
                implicitWidth: K.Units.mediumSpacing+K.Units.smallSpacing
                implicitHeight: implicitWidth
                radius: width/2
                color: row.editor.gaugeColor(row.position)
                opacity: row.shown ? 1 : 0.45
            }
            C.Label {
                text: row.sensorName
                elide: Text.ElideRight
                Layout.fillWidth: true
                opacity: row.shown ? 1 : 0.65
            }
            C.ToolButton {
                display: C.AbstractButton.IconOnly
                objectName: "eye"+row.position
                icon.name: row.shown ? "view-visible-symbolic" : "view-visible-off-symbolic"
                text: row.protectedRow ? "Keep at least one gauge visible" : (row.shown?"Hide ":"Show ")+row.sensorName
                Accessible.name: text
                C.ToolTip.text: text
                C.ToolTip.visible: hovered || visualFocus
                enabled: !row.protectedRow
                onClicked: row.editor.toggle(row.position)
            }
            C.Button {
                id: editButton
                objectName: "edit"+row.position
                text: row.opened ? "Close" : "Edit"
                Accessible.name: text+" "+row.sensorName
                onClicked: row.editor.current=row.opened ? -1 : row.position
            }
        }
        Loader {
            Layout.fillWidth: true
            active: row.opened
            visible: active
            sourceComponent: form
        }
    }
    Component {
        id: form
        GridLayout {
            columns: 2
            rowSpacing: K.Units.mediumSpacing
            columnSpacing: K.Units.largeSpacing
            component Caption: C.Label {
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                horizontalAlignment: Text.AlignRight
                Layout.leftMargin: K.Units.largeSpacing
            }
            Caption { text: "Sensor:" }
            C.ComboBox {
                Accessible.name: "Sensor"
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                model: M.names
                currentIndex: row.spec[0]
                onActivated: row.editor.update(row.position,0,currentIndex)
            }
            Caption { text: "KDE ID:"; visible: row.spec[0]===11 }
            C.TextField {
                Accessible.name: "KDE sensor ID"
                visible: row.spec[0]===11
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                text: row.spec[3]
                onTextEdited: row.editor.update(row.position,3,text)
            }
            Caption { text: "Style:"; visible: !row.editor.listMode }
            C.ComboBox {
                visible: !row.editor.listMode
                objectName: "styleBox"
                Accessible.name: "Style"
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                model: M.styles
                currentIndex: row.spec[1]
                onActivated: row.editor.update(row.position,1,currentIndex)
            }
            Caption { text: "Color:" }
            RowLayout {
                spacing: 0
                visible: !row.thermal
                Repeater {
                    model: ["Sky","Blue","Green","Violet","Amber","Teal","Rose"]
                    C.ToolButton {
                        required property int index
                        required property string modelData
                        Accessible.name: modelData
                        C.ToolTip.text: modelData
                        objectName: "swatch"+index
                        Accessible.checked: row.spec[2]===index
                        C.ToolTip.visible: hovered || visualFocus
                        Layout.preferredWidth: K.Units.gridUnit*1.7
                        Layout.preferredHeight: Layout.preferredWidth
                        contentItem: Item {
                            Rectangle {
                                anchors.centerIn: parent
                                width: K.Units.gridUnit
                                height: width
                                radius: width/2
                                color: M.colors[index]
                                border.width: row.spec[2]===index ? 2 : 0
                                border.color: K.Theme.textColor
                            }
                        }
                        onClicked: row.editor.update(row.position,2,index)
                    }
                }
            }
            C.Label { visible: row.thermal; text: "Automatic by temperature" }
            Caption { text: "Size:"; visible: !row.editor.desktop && !row.editor.vertical }
            C.CheckBox {
                visible: !row.editor.desktop && !row.editor.vertical
                objectName: "fitPanel"
                text: "Fit to panel height"
                checked: row.savedWidth===0
                onClicked: row.editor.setWidth(row.position,checked ? 0 : 46)
            }
            Caption { text: "Width:"; visible: !row.editor.desktop && !row.editor.vertical && row.savedWidth>0 }
            RowLayout {
                visible: !row.editor.desktop && !row.editor.vertical && row.savedWidth>0
                C.SpinBox {
                    Accessible.name: "Width in pixels"
                    from: 20; to: 320; editable:true
                    value: row.savedWidth || 46
                    onValueModified: row.editor.setWidth(row.position,value)
                }
                C.Label { text: "px" }
            }
            Item {}
            C.Button {
                text: "Remove gauge"
                objectName: "remove"
                icon.name: "edit-delete-symbolic"
                enabled: !row.protectedRow
                Layout.bottomMargin: K.Units.largeSpacing
                onClicked: row.editor.remove(row.position)
            }
        }
    }
}
