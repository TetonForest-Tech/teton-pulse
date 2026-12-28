import QtQuick
import QtQuick.Controls as C
import org.kde.kirigami as K

Gauge {
    id: dial
    preview: true
    required property bool selected
    required property int numberSize
    property string numeric: !valid ? "—" : memoryAmount ? amount : fan ? rpm :
        temp ? String(Math.round(fahrenheit ? val*1.8+32 : val)) :
        kind===0 || kind===3 ? String(+val.toFixed(1)) : label.split(/\s+/)[0]
    property string suffix: !valid ? "" : memoryAmount ? "GiB" : fan ? "RPM" :
        temp ? (fahrenheit ? "°F" : "°C") : kind===0 || kind===3 ? "%" : label.slice(numeric.length).trim()
    Rectangle {
        anchors.fill: parent
        anchors.margins: -K.Units.smallSpacing
        radius: K.Units.cornerRadius
        color: Qt.alpha(K.Theme.highlightColor,0)
        border.color: K.Theme.highlightColor
        border.width: 2
        visible: dial.selected
    }
    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: dial.mode===4 ? dial.height*0.19 : 0
        width: parent.width
        C.Label {
            anchors.horizontalCenter: parent.horizontalCenter
            width: [0,2,4].includes(dial.mode) ? dial.side*0.66 : parent.width*0.94
            horizontalAlignment: Text.AlignHCenter
            text: dial.numeric
            font.pixelSize: dial.numberSize
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        C.Label {
            width: parent.width*0.58
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            text: dial.suffix
            visible: text.length>0
            font.pixelSize: Math.round(dial.numberSize*0.75)
            minimumPixelSize: 6
            fontSizeMode: Text.Fit
        }
    }
}
