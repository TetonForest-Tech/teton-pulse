import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

ColumnLayout {
    id: page
    property string cfg_slotsJson: "[]"
    property int cfg_gaugeCount: 3
    property int cfg_gap: 10
    property int cfg_size: 46
    property bool cfg_fahrenheit: true
    property bool cfg_alerts: true
    property int cfg_hot: 90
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
        current+=delta
    }
    RowLayout {
        C.Label { text: "Gauges" }
        C.SpinBox { Layout.preferredWidth:86; from: 1; to: 6; value: page.cfg_gaugeCount; onValueModified: page.cfg_gaugeCount=value }
        C.Label { text: "Gap (px)" }
        C.SpinBox { Layout.preferredWidth:86; from: 0; to: 100; editable: true; value: page.cfg_gap; onValueModified: page.cfg_gap=value }
        C.Label { text: "Size (px)" }
        C.SpinBox { Layout.preferredWidth:86; from: 24; to: 96; editable: true; value: page.cfg_size; onValueModified: page.cfg_size=value }
    }
    C.ScrollView {
        Layout.fillWidth: true
        Layout.preferredHeight: page.cfg_size+24
        clip: true
        Row {
            spacing: page.cfg_gap
            Repeater {
                model: page.cfg_gaugeCount
                Gauge {
                    required property int index
                Layout.preferredWidth: 36
                    side: page.cfg_size
                    spec: page.specs[index]
                    fahrenheit: page.cfg_fahrenheit
                    hot: page.cfg_hot
                }
            }
        }
    }
    RowLayout {
        C.Label { text: "Edit gauge" }
        Repeater {
            model: page.cfg_gaugeCount
            C.Button {
                required property int index
                Layout.preferredWidth: 36
                text: index+1
                highlighted: page.current===index
                onClicked: page.current=index
            }
        }
        C.Button { Layout.preferredWidth:36; text: "←"; enabled: page.current>0; onClicked: page.move(-1) }
        C.Button { Layout.preferredWidth:36; text: "→"; enabled: page.current+1<page.cfg_gaugeCount; onClicked: page.move(1) }
    }
    K.FormLayout {
        Layout.fillWidth: true
        C.ComboBox {
            K.FormData.label: "Sensor"
            model: M.names
            currentIndex: page.chosen[0]
            onActivated: page.update(0,currentIndex)
        }
        C.TextField {
            K.FormData.label: "KDE sensor ID"
            visible: page.chosen[0]===11
            text: page.chosen[3]
            onTextEdited: page.update(3,text)
        }
        C.ComboBox {
            K.FormData.label: "Style"
            model: M.styles
            currentIndex: page.chosen[1]
            onActivated: page.update(1,currentIndex)
        }
        C.ComboBox {
            K.FormData.label: "Color"
            enabled: ![2,10].includes(page.chosen[0])
            model: ["Sky","Blue","Green","Violet","Amber","Teal","Rose"]
            currentIndex: page.chosen[2]
            onActivated: page.update(2,currentIndex)
        }
    }
    RowLayout {
        C.CheckBox { text:"Fahrenheit"; checked:page.cfg_fahrenheit; onToggled:page.cfg_fahrenheit=checked }
        C.CheckBox { text:"CPU alerts"; checked:page.cfg_alerts; onToggled:page.cfg_alerts=checked }
        C.Label { text:"Hot (°C)" }
        C.SpinBox { Layout.preferredWidth:86; from:60; to:100; value:page.cfg_hot; onValueModified:page.cfg_hot=value }
        C.Label { text: Math.round(page.cfg_hot*1.8+32)+"°F" }
    }
    C.Label { text:"Temperature colors change automatically. CPU alerts require a visible Hottest CPU gauge."; wrapMode: Text.Wrap; Layout.fillWidth:true }
    Item { Layout.fillHeight:true }
    RowLayout {
        C.Button {
            text: "Restore Onyx Classic"
            onClicked: {
                page.cfg_gaugeCount=3; page.cfg_gap=10; page.cfg_size=46
                page.cfg_slotsJson="[]"; page.cfg_fahrenheit=true
                page.cfg_alerts=true; page.cfg_hot=90; page.current=0
            }
        }
        Item { Layout.fillWidth:true }
        C.Label { text:"Publisher · Chris Fairfield"; opacity:0.75 }
    }
}
