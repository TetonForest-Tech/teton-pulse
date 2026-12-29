import QtQuick
import org.kde.ksysguard.sensors as S
import org.kde.ksysguard.formatter as F
import org.kde.plasma.plasma5support as Support
import "Linux.js" as Linux
import "Model.js" as M

Item {
    id: hw
    visible: false
    property bool active: true
    property var metadata: ({})
    property var devices: []
    function updateDevices() {
        const next=M.devices(tree.item?.items || [],metadata)
        if(JSON.stringify(next)!==JSON.stringify(devices)) devices=next
    }
    onMetadataChanged: updateDevices()
    readonly property bool scanning: pending.running
    property var readings: []
    function refresh() {
        devices=[]
        tree.active=false
        metadata=({})
        tree.active=Qt.binding(()=>hw.active)
        scan.restart()
        pending.restart()
    }
    function collect() {
        const list=[]
        for(let i=0;i<probes.count;i++) {
            const p=probes.itemAt(i)
            if(p) list.push(p.reading)
        }
        readings=list
    }
    Loader {
        id: tree
        active: hw.active
        sourceComponent: Catalog {}
        onActiveChanged: if(!active) hw.devices=[]
        onLoaded: { scan.restart(); pending.restart() }
    }
    Timer { id: pending; interval: 2400 }
    Timer {
        id: scan
        interval: 250
        onTriggered: if(hw.active) probe.connectSource(Linux.command)
    }
    Support.DataSource {
        id: probe
        engine: "executable"
        connectedSources: []
        onNewData: function(source,data) {
            disconnectSource(source)
            if(data["exit code"]!==0) return
            try { hw.metadata=JSON.parse(data.stdout) } catch(e) { hw.metadata=({}) }
        }
    }
    Connections {
        target: tree.item
        function onItemsChanged() {
            const ids=tree.item.items.filter(x=>M.deviceKind(x.id)).map(x=>x.id).join("|")
            if(ids!==hw.previousIds) {
                hw.previousIds=ids
                hw.metadata=({})
                scan.restart()
                pending.restart()
            }
            hw.updateDevices()
        }
    }
    property string previousIds: ""
    Repeater {
        id: probes
        model: hw.devices
        onItemAdded: Qt.callLater(hw.collect)
        onItemRemoved: Qt.callLater(hw.collect)
        delegate: Item {
            id: channel
            required property var modelData
            S.Sensor { id: source; enabled: true; sensorId: channel.modelData.id }
            readonly property bool ready: source.status===S.Sensor.Status.Ready && source.value!=null && source.value!==""
                && (modelData.kind===18 ? source.unit===F.Units.UnitRpm : source.unit===F.Units.UnitCelsius)
            readonly property var reading: Object.assign({},modelData,{
                value:ready ? Number(source.value) : NaN,
                maximum:source.maximum>0 ? source.maximum : modelData.maximum
            })
            onReadingChanged: Qt.callLater(hw.collect)
        }
    }
}
