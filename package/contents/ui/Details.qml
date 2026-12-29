import QtQuick
import "Model.js" as M
import QtQuick.Layouts
import QtQuick.Controls as C
import org.kde.kirigami as K
import org.kde.plasma.plasma5support as Support

C.Popup {
    id: popup
    required property var gauge
    popupType: C.Popup.Window
    focus: true
    width: K.Units.gridUnit*18
    padding: K.Units.largeSpacing
    readonly property var values: gauge.samples.filter(v=>v!==null)
    readonly property real low: values.length ? Math.min(...values) : NaN
    readonly property real high: values.length ? Math.max(...values) : NaN
    onOpened: { chart.requestPaint(); launch.forceActiveFocus() }
    onValuesChanged: if(visible) chart.requestPaint()
    Support.DataSource {
        id: app
        engine: "executable"
        connectedSources: []
        onNewData: function(source,data) { disconnectSource(source) }
    }
    contentItem: ColumnLayout {
        spacing: K.Units.mediumSpacing
        RowLayout {
            K.Heading {
                Layout.fillWidth: true
                level: 3
                text: popup.gauge.title
                textFormat: Text.PlainText
                elide: Text.ElideMiddle
            }
            C.ToolButton {
                icon.name: "window-close-symbolic"
                Accessible.name: qsTr("Close")
                C.ToolTip.text: Accessible.name
                C.ToolTip.visible: hovered || visualFocus
                onClicked: popup.close()
            }
        }
        K.Heading {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            level: 1
            text: popup.gauge.paired ? popup.gauge.label+(popup.gauge.warning ? qsTr(" · Hot") : "") : !popup.gauge.valid ? qsTr("Unavailable") : popup.gauge.label+(popup.gauge.warning ? qsTr(" · Hot") : "")
        }
        C.Label {
            Layout.fillWidth: true
            visible: !popup.gauge.valid || (popup.gauge.paired && !popup.gauge.otherValid)
            text: [24,27].includes(popup.gauge.kind) ? qsTr("Time remaining is shown when Plasma has a discharge estimate.") : qsTr("Open Gauges → Edit to choose another device or browse sensors.")
            wrapMode: Text.Wrap
        }
        C.Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: popup.gauge.sourceName
            visible: text!==popup.gauge.title
        }
        C.Label {
            Layout.fillWidth: true
            wrapMode: Text.WrapAnywhere
            font: K.Theme.smallFont
            textFormat: Text.PlainText
            text: popup.gauge.sourceId
            visible: text.length>0
        }
        C.Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: qsTr("Raw reading: %1").arg(popup.gauge.rawReading)
                +(popup.gauge.fan && popup.gauge.reportedMaximum>0
                  ? qsTr(" · Hardware maximum: %1 RPM").arg(popup.gauge.reportedMaximum) : "")
        }
        C.Button {
            visible: popup.gauge.deviceGauge && !!popup.gauge.hardware
            enabled: !popup.gauge.hardware?.scanning
            text: qsTr("Refresh hardware")
            icon.name: "view-refresh-symbolic"
            onClicked: popup.gauge.hardware.refresh()
        }
        C.Label {
            visible: popup.gauge.network
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            readonly property var totals: popup.gauge.session
            text: qsTr("Gauge session · %1").arg(popup.gauge.options.iface==="all" ? qsTr("All interfaces") : popup.gauge.options.iface)+"\n"+
                qsTr("Uploaded %1 · Downloaded %2").arg(M.scaled(totals?.up?.total,false,1,false)).arg(M.scaled(totals?.down?.total,false,1,false))
        }
        RowLayout {
            visible: popup.gauge.paired
            Repeater {
                model: 2
                RowLayout {
                    required property int index
                    Rectangle {
                        implicitWidth: K.Units.mediumSpacing
                        implicitHeight: implicitWidth
                        radius: width/2
                        color: parent.index ? popup.gauge.secondTint : popup.gauge.tint
                    }
                    C.Label {
                        text: popup.gauge.pairNames[parent.index]
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }
                }
            }
        }
        C.Label { text: qsTr("Last 60 seconds · automatic scale"); font: K.Theme.smallFont }
        Rectangle {
            color: K.Theme.alternateBackgroundColor
            radius: K.Units.cornerRadius
            Layout.fillWidth: true
            Layout.preferredHeight: K.Units.gridUnit*4
            DualChart {
                gauge: popup.gauge
                visible: popup.gauge.paired
                anchors.fill: parent
                anchors.margins: K.Units.smallSpacing
            }
            Canvas {
                visible: !popup.gauge.paired
                id: chart
                anchors.fill: parent
                anchors.margins: K.Units.smallSpacing
                onPaint: {
                    const ctx=getContext("2d")
                    ctx.clearRect(0,0,width,height)
                    ctx.strokeStyle=K.Theme.highlightColor
                    ctx.lineWidth=2
                    ctx.beginPath()
                    let gap=true
                    const series=popup.gauge.samples
                    series.forEach((v,i)=>{
                        if(v===null) {gap=true; return}
                        const x=width*(30-series.length+i)/29
                        const y=popup.high===popup.low ? height/2 : height-2-(height-4)*(v-popup.low)/(popup.high-popup.low)
                        if(gap) ctx.moveTo(x,y)
                        else ctx.lineTo(x,y)
                        gap=false
                    })
                    ctx.stroke()
                }
            }
            C.Label { anchors.centerIn: parent; visible: popup.values.length<2; text: qsTr("Waiting for samples…") }
        }
        C.Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            visible: !popup.gauge.paired
            text: qsTr("Min %1   ·   Max %2").arg(popup.gauge.format(popup.low)).arg(popup.gauge.format(popup.high))
        }
        C.Button {
            id: launch
            text: qsTr("Open System Monitor")
            icon.name: "utilities-system-monitor"
            onClicked: { app.connectSource("/usr/bin/plasma-systemmonitor"); popup.close() }
        }
    }
}
