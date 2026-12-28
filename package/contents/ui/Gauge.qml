import QtQuick
import QtQuick.Controls as QQC
import org.kde.ksysguard.sensors as Sensors
import org.kde.kirigami as Kirigami
import "Model.js" as M

Item {
    id: g
    property bool preview: false
    required property var spec
    required property real side
    required property real slotWidth
    required property bool fahrenheit
    required property int hot
    readonly property int kind: spec[0]
    readonly property int mode: preview && fan && spec[1]===3 ? 0 : spec[1]
    readonly property bool temp: kind===2 || kind===10
    readonly property real val: sensor.value == null || sensor.value === "" ? NaN : Number(sensor.value)
    readonly property bool valid: isFinite(val) && (!temp || val>0)
    readonly property color tint: !valid ? Kirigami.Theme.disabledTextColor : temp ? M.heat(val,hot) : M.colors[spec[2]]
    readonly property real limit: temp ? (preview ? hot : 100) : kind===9 ? 4000 : sensor.maximum>0 ? sensor.maximum :
        kind===5 ? 5000 : kind===6 || kind===7 ? 10485760 : 100
    readonly property real ratio: valid ? Math.max(0,Math.min(1,val/limit)) : 0
    readonly property bool fan: kind===9 || (kind===11 && /\/fan[0-9]+$/.test(spec[3]))
    readonly property bool memoryAmount: [1,4,8].includes(kind)
    readonly property bool stacked: fan || memoryAmount
    readonly property string amount: valid ? (val/1073741824).toLocaleString(Qt.locale("en_US"),"f",1) : "—"
    readonly property string rpm: valid ? Math.round(val).toLocaleString(Qt.locale("en_US"),"f",0) : "—"
    readonly property string label: !valid ? "—" : temp ? Math.round(fahrenheit ? val*1.8+32 : val)+(fahrenheit?"°F":"°C") :
        kind===0 || kind===3 ? val.toFixed(1)+"%" : memoryAmount ? amount+" GiB" :
        fan ? rpm+" RPM" : sensor.formattedValue
    width: slotWidth || side
    height: side
    Sensors.Sensor { id: sensor; sensorId: M.ids[g.kind] || g.spec[3] }
    property var samples: []
    Timer {
        running: g.mode===5
        interval: 2000
        repeat: true
        onTriggered: g.samples=g.samples.slice(-29).concat(g.ratio)
    }
    onSpecChanged: samples=[]
    Rectangle {
        anchors.fill: parent
        visible: g.mode===1
        color: Qt.rgba(g.tint.r,g.tint.g,g.tint.b,0.18)
        radius: 3
        Rectangle {
            anchors.bottom: parent.bottom
            height: parent.height*g.ratio
            width: parent.width
            radius: 3
            color: g.preview ? Qt.alpha(g.tint,0.36) : Qt.darker(g.tint,1.2)
        }
    }
    Canvas {
        id: face
        anchors.fill: parent
        property real fraction: g.ratio
        property color ink: g.tint
        property int styleId: g.mode
        property var points: g.samples
        onFractionChanged: requestPaint()
        onInkChanged: requestPaint()
        onStyleIdChanged: requestPaint()
        onPointsChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx=getContext("2d")
            ctx.clearRect(0,0,width,height)
            const pi=Math.PI
            ctx.strokeStyle=ink
            ctx.lineCap="round"
            if (styleId===5) {
                ctx.lineWidth=2
                ctx.beginPath()
                points.forEach((v,i)=>ctx.lineTo(width*(30-points.length+i)/29,height-2-v*(height-4)))
                ctx.stroke()
                return
            }
            if (styleId===1 || styleId===3) return
            const half=styleId===4
            const r=Math.min(width*0.44,height*(half ? 0.64 : 0.44))
            const y=half ? height*0.72 : height/2
            const start=half ? pi : -pi/2
            const span=half ? pi : pi*2
            ctx.lineWidth=Math.min(width,height)*0.096
            function stroke(a,b) {
                ctx.beginPath()
                ctx.arc(width/2,y,r,a,b)
                ctx.stroke()
            }
            if (styleId===2) {
                for(let i=0;i<12;i++) {
                    ctx.globalAlpha=(!g.preview && g.temp) || i<(g.preview ? Math.floor(fraction*12) : Math.round(fraction*12)) ? 1 : 0.2
                    stroke(start+i*span/12+0.135,start+(i+1)*span/12-0.135)
                }
            } else {
                ctx.globalAlpha=0.22
                stroke(start,start+span)
                ctx.globalAlpha=1
                if(fraction>0) stroke(start,start+span*fraction)
            }
            ctx.globalAlpha=1
        }
    }
    Text {
        id: reading
        visible: !g.preview
        anchors.centerIn: parent
        anchors.verticalCenterOffset: g.stacked ? (g.mode===4 ? 0.055 : -0.135)*g.height : g.mode===4 ? height*0.27 : 0
        width: [0,2,4].includes(g.mode) ? Math.min(g.width,g.height*(g.mode===4?1.45:1))*0.755 : g.width*0.94
        height: g.side*0.52
        text: g.memoryAmount ? g.amount : g.fan ? g.rpm : g.label
        color: g.mode===3 ? g.tint : g.mode===1 ? "white" : Kirigami.Theme.textColor
        style: g.mode===1 || g.mode===5 ? Text.Outline : Text.Normal
        styleColor: "#80000000"
        font.pixelSize: Math.round(g.side*(g.stacked ? 0.44 : 0.35))
        minimumPixelSize: 6
        fontSizeMode: Text.Fit
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        visible: !g.preview && g.stacked
        anchors.centerIn: parent
        anchors.verticalCenterOffset: g.height*(g.mode===4 ? 0.345 : 0.195)
        width: reading.width
        height: g.height*0.27
        text: g.memoryAmount ? "GiB" : "RPM"
        color: reading.color
        style: reading.style
        styleColor: reading.styleColor
        font.pixelSize: Math.max(6,Math.round(g.height*0.23))
        font.weight: Font.DemiBold
        minimumPixelSize: 5
        fontSizeMode: Text.Fit
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    HoverHandler { id: hover }
    QQC.ToolTip.visible: hover.hovered
    QQC.ToolTip.text: (g.kind===11 ? g.spec[3] : M.names[g.kind])+" · "+(g.valid ? g.label : "Sensor unavailable")
}
