import QtQuick
import QtQuick.Controls as C
import org.kde.kirigami as K

Gauge {
    id: dial
    preview: true
    required property bool selected
    Rectangle {
        anchors.fill: parent
        anchors.margins: -K.Units.smallSpacing
        radius: K.Units.cornerRadius
        color: Qt.alpha(K.Theme.highlightColor,0)
        border.color: K.Theme.highlightColor
        border.width: 2
        visible: dial.selected
    }
}
