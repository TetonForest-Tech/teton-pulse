import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

ConfigPage {
    id: page
    readonly property int selectedWidth: Number(cfg_widths.split(",")[current]) || 0
    function setWidth(w) {
        const widths=cfg_widths.split(",")
        widths[current]=w
        cfg_widths=widths.join(",")
    }
    readonly property var specs: M.slots(cfg_slotsJson)
    property int current: 0
    readonly property var chosen: specs[current]
    onCfg_gaugeCountChanged: current=Math.max(0,Math.min(current,cfg_gaugeCount-1))
    function update(i,value) {
        let copy=M.slots(cfg_slotsJson)
        copy[current][i]=value
        cfg_slotsJson=JSON.stringify(copy)
    }
    function move(delta) {
        let copy=M.slots(cfg_slotsJson)
        copy.splice(current+delta,0,copy.splice(current,1)[0])
        cfg_slotsJson=JSON.stringify(copy)
        const widths=cfg_widths.split(",")
        widths.splice(current+delta,0,widths.splice(current,1)[0])
        cfg_widths=widths.join(",")
        current+=delta
    }
    spacing: K.Units.largeSpacing
    property bool selectable: false
    readonly property bool monitoring: specs.slice(0,cfg_gaugeCount).some(s=>s[0]===2)
    function restoreClassic() {
        cfg_gaugeCount=3
        cfg_gap=10
        cfg_widths="0,0,0,0,0,0"
        cfg_slotsJson="[]"
        cfg_fahrenheit=true
        cfg_alerts=true
        cfg_hot=90
        current=0
    }
    RowLayout {
        Layout.fillWidth: true
        K.Heading { level: 3; text: "Live preview" }
        Item { Layout.fillWidth: true }
        C.Label { text: page.cfg_gaugeCount+(page.cfg_gaugeCount===1 ? " gauge  ·  " : " gauges  ·  ")+page.cfg_gap+" px gap"; opacity: 0.75 }
    }
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 92
        radius: 8
        color: K.Theme.alternateBackgroundColor
        border.color: Qt.alpha(K.Theme.textColor,0.14)
        Flickable {
            id: scroll
            anchors.fill: parent
            anchors.margins: 6
            contentWidth: Math.max(width,strip.implicitWidth+12)
            contentHeight: 64
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            C.ScrollBar.horizontal: C.ScrollBar { policy: C.ScrollBar.AsNeeded }
            Row {
                id: strip
                x: Math.max(6,(scroll.width-width)/2)
                y: 8
                spacing: page.cfg_gap
                Repeater {
                    model: page.cfg_gaugeCount
                    Gauge {
                        required property int index
                        side: 46
                        slotWidth: Number(page.cfg_widths.split(",")[index]) || 0
                        spec: page.specs[index]
                        fahrenheit: page.cfg_fahrenheit
                        hot: page.cfg_hot
                        Rectangle {
                            visible: page.selectable && page.current===parent.index
                            width: parent.width
                            height: 3
                            radius: 1.5
                            y: parent.height+6
                            color: K.Theme.highlightColor
                        }
                        TapHandler {
                            enabled: page.selectable
                            onTapped: page.current=parent.index
                        }
                    }
                }
            }
        }
    }
}
