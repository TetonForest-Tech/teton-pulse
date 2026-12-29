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
    readonly property bool thermal: [2,10,13,19].includes(spec[0]) || (spec[0]===11 && /\/temp(erature|[0-9]+)$/.test(spec[3]))
    readonly property int family: M.family(spec[0])
    readonly property bool paired: M.paired(family)
    readonly property bool network: M.network(family)
    readonly property var options: M.options(spec)
    readonly property bool isDevice: [18,19].includes(family)
    readonly property string pin: M.selector(spec)
    readonly property var selectedDevice: isDevice ? M.choose(family,pin,editor.hardware.readings) : null
    readonly property string sensorName: spec[0]===11 && spec[3] ? spec[3] : M.names[spec[0]]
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
                textFormat: Text.PlainText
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
            Caption { text: qsTr("Sensor:") }
            C.Button {
                objectName: "sensorType"
                readonly property alias dialog: groupPicker
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                icon.name: "view-list-tree-symbolic"
                text: M.names[row.family]
                Accessible.name: qsTr("Choose sensor: %1").arg(text)
                onClicked: groupPicker.open()
                GroupPicker {
                    id: groupPicker
                    editor: row.editor
                    kind: row.family
                    onSelected: k=>{
                        if(k!==row.family) row.editor.setSensor(row.position,k,"",k===11 ? row.spec[3] : "")
                    }
                }
            }
            Loader {
                active: row.network
                visible: false
                id: interfaces
                sourceComponent: Catalog {}
            }
            Caption { text: qsTr("Interface:"); visible: row.network }
            C.ComboBox {
                objectName: "interfaceBox"
                visible: row.network
                Accessible.name: qsTr("Network interface")
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                textRole: "label"
                model: M.interfaces(interfaces.item?.items || [],row.options.iface)
                currentIndex: model.findIndex(d=>d.key===row.options.iface)
                onActivated: i=>row.editor.option(row.position,"iface",model[i].key)
            }
            Caption { text: qsTr("Display:"); visible: pairStyle.visible }
            C.ComboBox {
                id: pairStyle
                objectName: "pairStyle"
                visible: row.paired && !row.editor.listMode
                Accessible.name: qsTr("Display")
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                model: [row.network ? qsTr("Stacked arrows") : qsTr("Stacked"),qsTr("Side by side"),qsTr("Dual history")]
                currentIndex: row.options.layout
                onActivated: i=>row.editor.option(row.position,"layout",i)
            }
            Caption { text: qsTr("Units:"); visible: row.network }
            C.ComboBox {
                visible: row.network
                objectName: "rateUnits"
                Accessible.name: qsTr("Network units")
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                model: [qsTr("Bytes per second"),qsTr("Bits per second")]
                currentIndex: row.options.bits ? 1 : 0
                onActivated: i=>row.editor.option(row.position,"bits",i===1)
            }
            Caption { text: qsTr("Decimals:"); visible: digits.visible }
            C.SpinBox {
                id: digits
                objectName: "precision"
                visible: row.network || row.family===21
                Accessible.name: qsTr("Decimal places")
                from: 0; to: 3
                value: row.options.precision
                onValueModified: row.editor.option(row.position,"precision",value)
            }
            Caption { text: qsTr("Device:"); visible: row.isDevice }
            C.ComboBox {
                id: devices
                objectName: "device"
                Accessible.name: qsTr("Device")
                visible: row.isDevice
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                textRole: "label"
                model: row.isDevice ? M.choices(row.family,row.pin,row.editor.hardware.devices) : []
                currentIndex: model.findIndex(d=>d.token===row.pin)
                onActivated: index=>{
                    const selection=model[index]
                    if(selection && selection.token!==row.pin)
                        row.editor.setSensor(row.position,row.family,selection.token)
                }
                C.ToolTip.visible: hovered || visualFocus
                C.ToolTip.text: currentText
            }
            Item { visible: row.isDevice }
            C.Label {
                objectName: "deviceState"
                visible: row.isDevice
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                readonly property var device: row.selectedDevice
                readonly property bool available: !!device && isFinite(device.value)
                text: available ? device.label+" · "+(row.family===18 ?
                        qsTr("%1 RPM").arg(device.value.toLocaleString(Qt.locale(),"f",0)) :
                        Math.round(row.editor.cfg_fahrenheit ? device.value*1.8+32 : device.value)+(row.editor.cfg_fahrenheit ? "°F" : "°C"))
                    : row.editor.hardware.scanning ? qsTr("Looking for devices…")
                    : qsTr("Reading unavailable. Refresh hardware or select a replacement. Your selection stays in place.")
                color: available || row.editor.hardware.scanning ? K.Theme.textColor : K.Theme.negativeTextColor
            }
            Item { visible: row.isDevice }
            C.Button {
                visible: row.isDevice
                objectName: "refreshHardware"
                icon.name: "view-refresh-symbolic"
                text: qsTr("Refresh hardware")
                enabled: !row.editor.hardware.scanning
                onClicked: row.editor.hardware.refresh()
            }
            Item {}
            C.Button {
                objectName: "browse"
                readonly property alias dialog: picker
                icon.name: "edit-find-symbolic"
                text: qsTr("Browse sensors…")
                onClicked: picker.open()
                SensorPicker {
                    id: picker
                    objectName: "picker"
                    onPicked: key=>{
                        row.editor.setSensor(row.position,11,"",key)
                    }
                }
            }
            Caption { text: qsTr("KDE ID:"); visible: row.spec[0]===11 }
            C.TextField {
                Accessible.name: qsTr("KDE sensor ID")
                visible: row.spec[0]===11
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                text: row.spec[3]
                onTextEdited: row.editor.update(row.position,3,text)
            }
            Caption { text: qsTr("Style:"); visible: !row.editor.listMode && !row.paired }
            C.ComboBox {
                visible: !row.editor.listMode && !row.paired
                objectName: "styleBox"
                Accessible.name: qsTr("Style")
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                model: M.styles
                currentIndex: row.spec[1]
                onActivated: row.editor.update(row.position,1,currentIndex)
            }
            Caption { text: qsTr("Maximum:"); visible: scale.visible }
            C.SpinBox {
                id: scale
                visible: !row.paired && !row.thermal && ![0,3,12,16,27].includes(row.spec[0]) && (row.editor.listMode || ![3,5].includes(row.spec[1]))
                Layout.maximumWidth: 260
                Layout.fillWidth: true
                from: 0; to: 2147483647
                editable: true
                value: Number(row.editor.cfg_limits.split(",")[row.position]) || 0
                textFromValue: (v,locale)=>v===0 ? qsTr("Automatic") : v.toLocaleString(locale,"f",0)
                valueFromText: (s,locale)=>s===qsTr("Automatic") ? 0 : Number.fromLocaleString(locale,s)
                Accessible.name: qsTr("Maximum in native sensor units")
                C.ToolTip.visible: hovered || visualFocus
                C.ToolTip.text: qsTr("Use raw units such as RPM or bytes per second. Zero uses the hardware range. Without a range only the number appears.")
                onValueModified: row.editor.cfg_limits=M.replaced(row.editor.cfg_limits,row.position,value)
            }
            Caption { text: row.family===20 ? qsTr("Upload:") : row.paired ? qsTr("First color:") : qsTr("Color:") }
            component Swatches: RowLayout {
                property bool second: false
                id: paletteRow
                readonly property int selected: second ? row.options.second : row.spec[2]
                spacing: 0
                visible: !row.thermal
                Repeater {
                    model: [qsTr("Sky"),qsTr("Blue"),qsTr("Green"),qsTr("Violet"),qsTr("Amber"),qsTr("Teal"),qsTr("Rose")]
                    C.ToolButton {
                        required property int index
                        required property string modelData
                        Accessible.name: modelData
                        C.ToolTip.text: modelData
                        objectName: (paletteRow.second ? "secondSwatch" : "swatch")+index
                        Accessible.checked: paletteRow.selected===index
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
                                border.width: paletteRow.selected===index ? 2 : 0
                                border.color: K.Theme.textColor
                            }
                        }
                        onClicked: {
                            if(paletteRow.second) row.editor.option(row.position,"second",index)
                            else {
                                if(row.paired && !row.spec[4]) row.editor.option(row.position,"second",row.options.second)
                                row.editor.update(row.position,2,index)
                            }
                        }
                    }
                }
            }
            Swatches {}
            Caption { visible: row.paired; text: row.family===20 ? qsTr("Download:") : qsTr("Second color:") }
            Swatches { visible: row.paired; second: true }
            C.Label { visible: row.thermal; text: qsTr("Automatic by temperature") }
            Caption { text: qsTr("Size:"); visible: !row.editor.desktop && !row.editor.vertical }
            C.CheckBox {
                visible: !row.editor.desktop && !row.editor.vertical
                objectName: "fitPanel"
                text: qsTr("Fit to panel height")
                checked: row.savedWidth===0
                onClicked: row.editor.setWidth(row.position,checked ? 0 : Number(row.editor.cfg_manualWidths.split(",")[row.position]) || 46)
            }
            Caption { text: qsTr("Width:"); visible: !row.editor.desktop && !row.editor.vertical && row.savedWidth>0 }
            RowLayout {
                visible: !row.editor.desktop && !row.editor.vertical && row.savedWidth>0
                C.SpinBox {
                    Accessible.name: qsTr("Width in pixels")
                    from: 20; to: 320; editable:true
                    value: row.savedWidth || 46
                    onValueModified: row.editor.setWidth(row.position,value)
                }
                C.Label { text: qsTr("px") }
            }
            Item {}
            C.Button {
                text: qsTr("Remove gauge")
                objectName: "remove"
                icon.name: "edit-delete-symbolic"
                enabled: !row.protectedRow
                Layout.bottomMargin: K.Units.largeSpacing
                onClicked: row.editor.remove(row.position)
            }
        }
    }
}
