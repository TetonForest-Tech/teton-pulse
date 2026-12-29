import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

Item {
    id: view
    required property bool active
    required property var specs
    required property var shown
    required property bool names
    required property int arrangement
    required property int gap
    required property int hot
    required property bool fahrenheit
    property var hardware: null
    property int fontChoice: 0
    property string limits: "0,0,0,0,0,0"
    property bool previewMode: false
    property int selection: -1
    signal chosen(int slot)

    readonly property bool listing: arrangement===2
    readonly property int count: Math.max(1,shown.length)
    readonly property int columns: listing ? 1 : arrangement===0 ? count : Math.ceil(Math.sqrt(count))
    readonly property int rows: Math.ceil(count/columns)
    readonly property int pad: K.Units.largeSpacing
    readonly property int gutter: listing ? K.Units.smallSpacing : gap
    readonly property int labelHeight: !listing && names ? Math.ceil(metrics.height)+K.Units.smallSpacing : 0
    readonly property int rowHeight: Math.ceil(metrics.height)+K.Units.mediumSpacing
    readonly property int unit: K.Units.gridUnit
    readonly property int minimumWidth: pad*2+(listing ? 15*unit : columns*3*unit+(columns-1)*gap)
    readonly property int minimumHeight: pad*2+rows*(listing ? rowHeight : 3*unit+labelHeight)+(rows-1)*gutter
    readonly property real available: Math.max(1,width-2*pad)
    readonly property real cellWidth: (available-(columns-1)*gutter)/columns
    readonly property real cellHeight: (height-2*pad-(rows-1)*gutter)/rows
    readonly property real size: Math.max(1,Math.floor(Math.min(cellWidth,cellHeight-labelHeight)))
    readonly property real itemHeight: listing ? rowHeight : size+labelHeight
    implicitWidth: listing ? unit*21 : pad*2+columns*5*unit+(columns-1)*gap
    implicitHeight: listing ? minimumHeight : 2*pad+rows*((previewMode ? 3.5 : 5)*unit+labelHeight)+(rows-1)*gutter
    clip: true
    FontMetrics { id: metrics; font: K.Theme.defaultFont }

    function gaugeColor(slot) {
        const position=shown.indexOf(slot)
        const item=position>=0 && position<items.count ? items.itemAt(position) : null
        return item ? item.tint : M.colors[specs[slot][2]]
    }

    Repeater {
        id: items
        model: view.active ? view.shown.length : 0
        delegate: Item {
            id: cell
            required property int index
            readonly property int slot: view.shown[index] ?? 0
            readonly property int line: Math.floor(index/view.columns)
            readonly property int lineCount: Math.min(view.columns,view.count-line*view.columns)
            readonly property string title: reading.title
            readonly property color tint: reading.tint
            width: view.listing ? view.available : view.size
            height: view.itemHeight
            x: Math.round((view.width-lineCount*width-(lineCount-1)*view.gutter)/2+(index%view.columns)*(width+view.gutter))
            y: Math.round((view.height-view.rows*height-(view.rows-1)*view.gutter)/2+line*(height+view.gutter))
            activeFocusOnTab: view.listing && !view.previewMode
            Keys.onReturnPressed: reading.showDetails()
            Keys.onSpacePressed: reading.showDetails()
            Accessible.onPressAction: reading.showDetails()
            Accessible.name: reading.description
            Accessible.role: activeFocusOnTab ? Accessible.Button : Accessible.StaticText
            TapHandler {
                enabled: view.previewMode || view.listing
                onTapped: view.previewMode ? view.chosen(cell.slot) : reading.showDetails()
            }
            // Reuse the same reader in all three arrangements.
            PreviewDial {
                id: reading
                hardware: view.hardware
                interactive: !view.previewMode
                upper: Number(view.limits.split(",")[cell.slot]) || 0
                visible: !view.listing
                spec: view.specs[cell.slot]
                side: view.size
                slotWidth: 0
                fontChoice: view.fontChoice
                compact: false
                selected: view.selection===cell.slot
                fahrenheit: view.fahrenheit
                hot: view.hot
            }
            C.Label {
                visible: !view.listing && view.names
                anchors.bottom: parent.bottom
                width: parent.width
                height: view.labelHeight
                font: K.Theme.smallFont
                text: implicitTitle.width<=width ? cell.title : M.shortNames[reading.kind]
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignBottom
                elide: Text.ElideRight
                TextMetrics { id: implicitTitle; text: cell.title; font: K.Theme.smallFont }
            }
            Rectangle {
                visible: view.listing && (view.selection===cell.slot || cell.activeFocus)
                anchors.fill: parent
                anchors.leftMargin: -K.Units.smallSpacing
                anchors.rightMargin: -K.Units.smallSpacing
                radius: K.Units.cornerRadius
                color: Qt.alpha(K.Theme.highlightColor,0.08)
                border.color: K.Theme.highlightColor
            }
            RowLayout {
                anchors.fill: parent
                visible: view.listing
                spacing: K.Units.largeSpacing
                C.Label {
                    Layout.preferredWidth: Math.min(view.unit*8,view.available*0.39)
                    text: cell.title
                    elide: Text.ElideRight
                }
                C.ProgressBar {
                    visible: !reading.paired
                    topInset: 0
                    bottomInset: 0
                    padding: 0
                    Layout.preferredHeight: K.Units.mediumSpacing
                    Layout.fillWidth: true
                    Layout.minimumWidth: view.unit
                    opacity: reading.limit && reading.valid ? 1 : 0
                    value: reading.ratio
                    Accessible.name: cell.title
                    background: Rectangle {
                        implicitHeight: K.Units.mediumSpacing
                        radius: height/2
                        color: Qt.alpha(K.Theme.textColor,0.12)
                    }
                    contentItem: Item {
                        implicitHeight: K.Units.mediumSpacing
                        Rectangle {
                            height: parent.height
                            width: parent.width*reading.ratio
                            radius: height/2
                            color: reading.tint
                        }
                    }
                }
                C.Label {
                    Layout.fillWidth: reading.paired
                    Layout.preferredWidth: reading.paired ? view.available*0.54 : Math.max(6*view.unit,view.available*0.24)
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 6
                    horizontalAlignment: Text.AlignRight
                    font: K.Theme.fixedWidthFont
                    text: (reading.warning ? "! " : "")+reading.label
                    elide: Text.ElideRight
                }
            }
        }
    }
}
