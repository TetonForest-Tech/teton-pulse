import QtQuick
import QtQuick.Controls as QQC
import org.kde.ksysguard.sensors as Sensors
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.formatter as F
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
    property int upper: 0
    property bool interactive: !preview
    readonly property int mode: spec[1]
    Loader { id: catalog; active: M.automatic(g.kind); sourceComponent: Catalog {} }
    property var hardware: null
    readonly property bool deviceGauge: [18,19].includes(M.family(kind))
    readonly property bool managed: [18,19].includes(kind)
    readonly property string token: M.selector(spec)
    readonly property var device: deviceGauge ? M.choose(M.family(kind),token,hardware?.readings || []) : null
    readonly property string key: managed ? device?.id || "" :
        M.automatic(kind) ? M.discover(kind,catalog.item?.items || []) : M.ids[kind] || spec[3]
    readonly property string sourceName: device?.label || sensor.name || title
    readonly property string sourceId: key || (token.startsWith("id:") ? token.slice(3) : "")
    readonly property real reportedMaximum: managed ? device?.maximum || 0 : sensor.maximum>0 ? sensor.maximum : device?.maximum || 0
    readonly property string rawUnit: fan ? "RPM" : temp ? "°C" : percent ? "%" :
        memoryAmount || sensor.unit===F.Units.UnitByte ? "B" :
        sensor.unit===F.Units.UnitByteRate ? "B/s" : sensor.unit===F.Units.UnitMegaHertz ? "MHz" :
        sensor.unit===F.Units.UnitHertz ? "Hz" : sensor.unit===F.Units.UnitWatt ? "W" :
        F.Formatter.formatValueShowNull(1,sensor.unit,F.Units.MetricPrefixUnity).replace(/^[0-9.,\s\u200b]+/,"")
    readonly property string rawReading: valid ? String(val)+" "+rawUnit : "—"
    readonly property string title: kind===11 ? sensor.name || key || M.names[kind] :
        managed && token==="max" ? (kind===18 ? qsTr("Fastest fan") : qsTr("Hottest drive")) :
        managed && token && device ? device.label : M.names[kind]
    readonly property bool temp: [2,10,13,19].includes(kind) || (kind===11 && sensor.unit===F.Units.UnitCelsius)
    readonly property real val: managed ? device?.value ?? NaN : sensor.status!==Sensors.Sensor.Status.Ready || sensor.value==null || sensor.value==="" || !key ? NaN : Number(sensor.value)
    readonly property bool valid: isFinite(val) && (!temp || val>0)
    readonly property bool warning: valid && temp && val>=hot
    readonly property color tint: !valid ? Kirigami.Theme.disabledTextColor : temp ? M.heat(val,hot) : M.colors[spec[2]]
    readonly property bool percent: [0,3,12,16].includes(kind) || (kind===11 && sensor.unit===F.Units.UnitPercent)
    readonly property real limit: temp ? hot : upper>0 ? upper : percent ? 100 : reportedMaximum
    readonly property real ratio: M.fraction(val,limit)
    readonly property bool fan: [9,18].includes(kind) || (kind===11 && sensor.unit===F.Units.UnitRpm) || /\/fan[0-9]+$/.test(key)
    readonly property bool memoryAmount: [1,4,8].includes(kind)
    function format(v) {
        const loc=Qt.locale().name==="C" ? Qt.locale("en_US") : Qt.locale()
        if(!isFinite(v)) return "—"
        if(temp) return Math.round(fahrenheit ? v*1.8+32 : v).toLocaleString(loc,"f",0)+(fahrenheit?"°F":"°C")
        if(percent) return v.toLocaleString(loc,"f",v%1===0?0:1)+"%"
        if(memoryAmount) return (v/1073741824).toLocaleString(loc,"f",1)+" GiB"
        if(fan) return Math.round(v).toLocaleString(loc,"f",0)+" RPM"
        return F.Formatter.formatValueShowNull(v,sensor.unit)
    }
    readonly property string label: valid ? format(val) : "—"
    readonly property string description: title+" · "+(valid ? label : qsTr("Sensor unavailable"))+(warning ? " · "+qsTr("Hot") : "")
    width: slotWidth || side
    height: side
    Sensors.Sensor { id: sensor; sensorId: g.managed ? "" : g.key }
    property var history: []
    readonly property var samples: history.map(x=>x.v)
    function sample(now) {
        history=history.filter(x=>now>=x.time && now-x.time<60000).slice(-29).concat([{v:valid ? val : null,time:now}])
    }
    Timer {
        running: g.interactive || g.mode===5
        interval: 2000
        repeat: true
        onTriggered: g.sample(Date.now())
    }
    // A maximum series follows the fastest/hottest reading even as the winner changes.
    readonly property string seriesKey: managed && token==="max" ? kind+":max" : key
    onSeriesKeyChanged: history=[]
    onInteractiveChanged: if(!interactive) history=[]
    Accessible.name: description
    Accessible.role: interactive ? Accessible.Button : Accessible.StaticText
    Accessible.onPressAction: showDetails()
    activeFocusOnTab: interactive
    function showDetails() { if(interactive) details.open() }
    Keys.onSpacePressed: showDetails()
    Keys.onReturnPressed: showDetails()
    Keys.onEnterPressed: showDetails()
    TapHandler { enabled: g.interactive; onTapped: g.showDetails() }
    Loader {
        id: details
        active: false
        function open() {
            active=true
            if(item) item.open()
        }
        sourceComponent: Details {
            gauge: g
            objectName: "readingDetails"
            onClosed: details.active=false
        }
    }
    readonly property var popup: details.item
    Rectangle {
        anchors.fill: parent
        visible: g.activeFocus
        color: "transparent"
        border.color: Kirigami.Theme.highlightColor
        border.width: 2
    }
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        height: Math.max(1,Math.round(g.height*0.05))
        width: parent.width*0.58
        radius: height/2
        color: g.tint
        visible: g.mode===3 || (!g.limit && g.mode!==5)
    }
    Rectangle {
        anchors.fill: parent
        visible: g.mode===1 && g.limit>0
        color: Qt.rgba(g.tint.r,g.tint.g,g.tint.b,0.08)
        radius: 3
        Rectangle {
            anchors.bottom: parent.bottom
            height: parent.height*g.ratio
            width: parent.width
            radius: 3
            color: Qt.alpha(g.tint,0.27)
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
                const valid=points.filter(v=>v!==null)
                const max=Math.max(0,...valid), min=Math.min(...valid)
                let startLine=true
                ctx.globalAlpha=0.45
                points.forEach((v,i)=>{
                    if(v===null) {startLine=true; return}
                    const x=width*(30-points.length+i)/29
                    const y=height-2-(max===min ? 0.5 : (v-min)/(max-min))*(height-4)
                    if(startLine) ctx.moveTo(x,y)
                    else ctx.lineTo(x,y)
                    startLine=false
                })
                ctx.stroke()
                ctx.globalAlpha=1
                return
            }
            if (!g.limit || styleId===1 || styleId===3) return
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
                    ctx.globalAlpha=i<Math.floor(fraction*12) ? 1 : 0.2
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
    readonly property bool ring: limit>0 && [0,2,4].includes(mode)
    readonly property real diameter: ring ? Math.min(width,height) : height
    property int fontChoice: 0
    property bool compact: side<=54
    readonly property bool inlineUnit: compact && (percent || temp)
    readonly property bool singleLine: inlineUnit || !suffix.length
    readonly property real scaleFactor: [1,0.72,0.91,1.14][fontChoice] || 1
    readonly property real target: compact ? (singleLine ? 0.38 : 0.39) : (ring ? 0.25 : 0.30)
    property int numberSize: Math.max(1,Math.round(diameter*target*scaleFactor))
    property string numeric: !valid ? "—" : percent ? label.slice(0,-1) : temp ? label.slice(0,-2) : label.split(/\s+(?=[^0-9])/)[0]
    property string suffix: !valid ? "" : label.slice(numeric.length).trim()
    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: g.mode===4 && g.ring ? g.height*0.19 : 0
        spacing: -Math.round(g.diameter*0.065)
        width: g.ring ? g.diameter*(g.singleLine ? 0.75 : 0.68) : parent.width*0.96
        component Line: Text {
            color: Kirigami.Theme.textColor
            textFormat: Text.PlainText
            width: parent.width
            minimumPixelSize: 1
            fontSizeMode: Text.Fit
            font.weight: g.compact ? Font.Normal : Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            style: g.mode===5 ? Text.Outline : Text.Normal
            styleColor: Kirigami.Theme.backgroundColor
        }
        Line {
            objectName: "number"
            height: g.diameter*(g.singleLine ? 0.61 : !g.compact ? 0.41 : g.ring ? 0.51 : 0.57)
            text: (g.inlineUnit && g.warning ? "! " : "")+g.numeric+(g.inlineUnit ? g.suffix : "")
            font.pixelSize: Math.max(1,g.numberSize)
        }
        Line {
            objectName: "unit"
            height: g.diameter*(g.ring ? 0.27 : 0.31)
            font.weight: Font.DemiBold
            text: (g.warning ? "! " : "")+g.suffix
            visible: !g.singleLine
            font.pixelSize: Math.max(1,Math.round(g.numberSize*(g.compact ? 0.57 : 0.69)))
        }
    }
    HoverHandler { id: hover }
    QQC.ToolTip.visible: (hover.hovered || activeFocus) && !details.active
    QQC.ToolTip.text: description+(device ? "\n"+device.label : "")
}
