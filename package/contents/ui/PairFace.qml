import QtQuick
import org.kde.kirigami as K
import "Model.js" as M

Item {
    id: face
    required property var gauge
    readonly property bool wide: gauge.options.layout===1 && (width>=height*1.6 || width>=136)
    readonly property bool graph: gauge.options.layout===2
    readonly property bool graphBeside: graph && width>height*1.7
    readonly property int chartWidth: graphBeside ? Math.round(width*0.40) : 0
    DualChart {
        visible: face.graph
        gauge: face.gauge
        width: face.graphBeside ? face.chartWidth-K.Units.smallSpacing : parent.width
        height: face.graphBeside ? parent.height : parent.height*0.32
        anchors.bottom: parent.bottom
    }
    Repeater {
        model: 2
        Item {
            id: line
            required property int index
            readonly property var g: face.gauge
            readonly property real room: face.height*(face.graph && !face.graphBeside ? 0.68 : 1)
            readonly property real gap: face.wide ? K.Units.mediumSpacing : 0
            width: (face.width-face.chartWidth-gap)/(face.wide ? 2 : 1)
            height: room/(face.wide ? 1 : 2)
            x: face.chartWidth+(face.wide ? index*(width+gap) : 0)
            y: face.wide ? 0 : index*height
            Text {
                id: marker
                width: Math.min(parent.width*0.21,parent.height*1.2)
                height: parent.height
                text: line.index && line.g.warning ? "!" : line.g.marks[line.index]
                color: line.index ? line.g.secondTint : line.g.tint
                font.bold: true
                font.pixelSize: Math.max(1,Math.round(Math.min(height*0.79,width*1.25,24)*line.g.scaleFactor))
                fontSizeMode: Text.Fit
                minimumPixelSize: 1
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                objectName: "pairValue"+line.index
                anchors.left: marker.right
                width: Math.max(1,parent.width-marker.width-1)
                height: parent.height
                text: line.index ? line.g.otherText : line.g.firstText
                color: K.Theme.textColor
                textFormat: Text.PlainText
                font.pixelSize: Math.max(1,Math.round(Math.min(line.room*0.36,22)*line.g.scaleFactor))
                fontSizeMode: Text.Fit
                minimumPixelSize: 1
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
