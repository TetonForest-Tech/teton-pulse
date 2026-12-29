import QtQuick

Canvas {
    id: chart
    required property var gauge
    readonly property var points: gauge.history
    readonly property color first: gauge.tint
    readonly property color second: gauge.secondTint
    onPointsChanged: requestPaint()
    onFirstChanged: requestPaint()
    onSecondChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        const c=getContext("2d")
        c.clearRect(0,0,width,height)
        const peak=k=>Math.max(1,...points.map(p=>p[k] || 0))
        const common=Math.max(peak("v"),peak("other"))
        function line(key,color) {
            const max=[20,21,23].includes(gauge.kind) ? common : peak(key)
            let start=true
            c.beginPath()
            c.strokeStyle=color
            c.lineWidth=1.8
            for(let i=0;i<points.length;i++) {
                const v=points[i][key]
                if(v==null) { start=true; continue }
                const x=width*(30-points.length+i)/29
                const y=height-2-(height-4)*Math.max(0,v)/max
                if(start) c.moveTo(x,y)
                else c.lineTo(x,y)
                start=false
            }
            c.stroke()
        }
        line("v",first)
        line("other",second)
    }
}
