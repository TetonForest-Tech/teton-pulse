import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as C
import org.kde.kirigami as K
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
    readonly property bool desktop: !horizontal && !vertical
    readonly property var visibleRows: M.visibleRows(Math.max(1,Math.min(6,cfg.gaugeCount)),cfg.hiddenMask)
    readonly property bool monitor: cfg.alerts && visibleRows.some(i=>[2,22].includes(specs[i][0]))
    Hardware {
        id: inventory
        active: root.visibleRows.some(i=>[18,19].includes(M.family(root.specs[i][0])))
    }
    property var alertState: ({})
    onMonitorChanged: alertState=({})
    Connections {
        target: root.cfg
        ignoreUnknownSignals: true
        function onHotChanged() { root.alertState=({}) }
    }
    Component.onCompleted: {
        const mapped=M.gapFor(cfg.gap)
        if(cfg.gap!==mapped) cfg.gap=mapped
    }
    implicitWidth: desktop ? 16*K.Units.gridUnit : 200
    implicitHeight: desktop ? 13*K.Units.gridUnit : 54
    Sensors.Sensor { id: cpu; sensorId: root.monitor ? "cpu/all/maximumTemperature" : "" }
    Support.DataSource {
        id: notifier
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName,data) { disconnectSource(sourceName)
            if(data["exit code"]!==0) console.warn("Teton Pulse notification failed",data.stderr) }
    }
    Timer {
        running: root.monitor
        interval: 2000
        repeat: true
        onTriggered: {
            const c=cpu.status===Sensors.Sensor.Status.Ready ? Number(cpu.value) : NaN
            if(M.alertDue(root.alertState,c>0 && c<150 ? c : NaN, root.cfg.hot, Date.now())) {
                const t=root.cfg.fahrenheit ? Math.round(c*1.8+32)+"°F" : Math.round(c)+"°C"
                notifier.connectSource("/usr/bin/notify-send -a 'Teton Pulse' -i temperature-high -u critical 'CPU running hot' 'Hottest core reached "+t+". Check load and airflow.'")
            }
        }
    }
    fullRepresentation: Item {
        id: panel
        FontMetrics { id: captionFont; font: K.Theme.smallFont }
        readonly property int captionHeight: Math.ceil(captionFont.height)+K.Units.smallSpacing
        readonly property bool tooShort: root.horizontal && height < 2*K.Units.gridUnit+captionHeight
        readonly property bool withNames: root.cfg.showNames && !tooShort
        // Configuration dialogs use a separate QML engine. Share only the
        // capability, never overwrite the user's preference as the panel resizes.
        function reportSpace() {
            if(height>0 && root.cfg.shortPanel!==tooShort) root.cfg.shortPanel=tooShort
        }
        Component.onCompleted: reportSpace()
        onTooShortChanged: Qt.callLater(reportSpace)
        onHeightChanged: Qt.callLater(reportSpace)
        Layout.minimumWidth: root.desktop ? desk.minimumWidth : root.vertical ? 20 : gauges.implicitWidth
        Layout.preferredWidth: root.desktop ? desk.implicitWidth : gauges.implicitWidth
        Layout.maximumWidth: root.horizontal ? gauges.implicitWidth : Infinity
        Layout.minimumHeight: root.desktop ? desk.minimumHeight : root.horizontal ? 20 : gauges.implicitHeight
        Layout.preferredHeight: root.desktop ? desk.implicitHeight : gauges.implicitHeight
        DesktopView {
            id: desk
            anchors.fill: parent
            visible: root.desktop
            active: root.desktop
            hardware: inventory
            specs: root.specs
            fontChoice: root.cfg.gaugeFont
            limits: root.cfg.limits
            shown: root.visibleRows
            names: root.cfg.desktopNames
            arrangement: root.cfg.arrangement
            gap: M.gapFor(root.cfg.gap)
            hot: root.cfg.hot
            fahrenheit: root.cfg.fahrenheit
        }
        Grid {
            id: gauges
            anchors.centerIn: parent
            spacing: M.gapFor(root.cfg.gap)
            columns: root.vertical ? 1 : root.visibleRows.length
            horizontalItemAlignment: Grid.AlignHCenter
            Repeater {
                model: root.desktop ? 0 : root.visibleRows.length
                Column {
                    required property int index
                    readonly property int slot: root.visibleRows[index] ?? 0
                    Gauge {
                        id: reading
                        horizontalPanel: root.horizontal
                        hardware: inventory
                        fontChoice: root.cfg.gaugeFont
                        upper: Number(root.cfg.limits.split(",")[parent.slot]) || 0
                        spec: root.specs[parent.slot]
                        side: root.horizontal ? Math.max(1,panel.height-(panel.withNames ? panel.captionHeight : 0)) :
                              root.vertical ? Math.max(1,panel.width) : 46
                        slotWidth: root.vertical ? 0 : Number(root.cfg.widths.split(",")[parent.slot]) || 0
                        fahrenheit: root.cfg.fahrenheit
                        hot: root.cfg.hot
                    }
                    C.Label {
                        visible: panel.withNames
                        width: reading.width
                        height: panel.captionHeight
                        text: M.shortNames[reading.kind]
                        font: K.Theme.smallFont
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignBottom
                    }
                }
            }
        }
    }
}
