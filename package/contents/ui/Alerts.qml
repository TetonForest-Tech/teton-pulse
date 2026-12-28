import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K

Editor {
    id: page
    function degrees(c) { return cfg_fahrenheit ? Math.round(c*1.8+32)+"°F" : c+"°C" }
    K.Heading { level:3; text:"CPU temperature" }
    C.Switch {
        text:"Show desktop notifications"
        checked:page.cfg_alerts
        onClicked:page.cfg_alerts=checked
    }
    C.Label {
        visible: !page.monitoring
        text:"Add Hottest CPU under Gauges to activate notifications."
        Layout.fillWidth:true
        wrapMode:Text.Wrap
    }
    RowLayout {
        C.Label { text:"Hot threshold" }
        C.SpinBox {
            from:60; to:100; editable:true
            value:page.cfg_hot
            onValueModified:page.cfg_hot=value
        }
        C.Label { text:"°C   /   "+Math.round(page.cfg_hot*1.8+32)+"°F" }
    }
    C.Label {
        Layout.fillWidth:true
        wrapMode:Text.Wrap
        text:"CPU and SSD temperature colors follow this threshold. Only the CPU sends alerts."
        opacity:0.8
    }
    C.Label {
        visible:page.cfg_alerts
        Layout.fillWidth:true
        wrapMode:Text.Wrap
        text:"Notify after 6 seconds at "+page.degrees(page.cfg_hot)+" or higher, or immediately at "+page.degrees(page.cfg_hot+5)+". Alerts reset at "+page.degrees(page.cfg_hot-5)+" or below."
    }
    Item { Layout.fillHeight:true }
}
