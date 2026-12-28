import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as Core
import org.kde.plasma.plasma5support as Support
import org.kde.ksysguard.sensors as Sensors
import "Model.js" as M

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    readonly property var cfg: Plasmoid.configuration
    readonly property var specs: M.slots(cfg.slotsJson)
    readonly property bool vertical: Plasmoid.formFactor===Core.Types.Vertical
    readonly property bool horizontal: Plasmoid.formFactor===Core.Types.Horizontal
    readonly property var visibleRows: M.visibleRows(cfg.gaugeCount,cfg.hiddenMask)
    readonly property bool monitor: cfg.alerts && visibleRows.some(i=>specs[i][0]===2)
    implicitWidth: 200
    implicitHeight: 54
    Sensors.Sensor { id: cpu; sensorId: root.monitor ? "cpu/all/maximumTemperature" : "" }
    Support.DataSource {
        id: notifier
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName,data) { disconnectSource(sourceName) }
    }
    Timer {
        running: root.monitor
        interval: 2000
        repeat: true
        onTriggered: {
            const c=Number(cpu.value)
            if(M.alertDue(c>0 && c<150 ? c : NaN, root.cfg.hot, Date.now())) {
                const t=root.cfg.fahrenheit ? Math.round(c*1.8+32)+"°F" : Math.round(c)+"°C"
                notifier.connectSource("/usr/bin/notify-send -a 'Onyx' -i temperature-high -u critical 'CPU running hot' 'Hottest core reached "+t+". Check load and airflow.'")
            }
        }
    }
    fullRepresentation: Item {
        id: panel
        Layout.minimumWidth: root.vertical ? 20 : gauges.implicitWidth
        Layout.preferredWidth: gauges.implicitWidth
        Layout.maximumWidth: root.horizontal ? gauges.implicitWidth : Infinity
        Layout.minimumHeight: root.horizontal ? 20 : gauges.implicitHeight
        Layout.preferredHeight: gauges.implicitHeight
        Grid {
            id: gauges
            anchors.centerIn: parent
            spacing: root.cfg.gap
            columns: root.vertical ? 1 : root.visibleRows.length
            horizontalItemAlignment: Grid.AlignHCenter
            Repeater {
                model: root.visibleRows.length
                Gauge {
                    required property int index
                    spec: root.specs[root.visibleRows[index]]
                    side: root.horizontal ? Math.max(1,panel.height) : root.vertical ? Math.max(1,panel.width) : 46
                    slotWidth: root.vertical ? 0 : Number(root.cfg.widths.split(",")[root.visibleRows[index]]) || 0
                    fahrenheit: root.cfg.fahrenheit
                    hot: root.cfg.hot
                }
            }
        }
    }
}
