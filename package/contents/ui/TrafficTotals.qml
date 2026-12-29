import QtQuick
import org.kde.ksysguard.sensors as S
import "Model.js" as M

Item {
    id: session
    required property string iface
    readonly property string prefix: "network/"+iface+"/total"
    property var up: null
    property var down: null
    function record(s) {
        if(s.status!==S.Sensor.Status.Ready || s.value==null || s.value==="") return
        if(s===tx) up=M.advance(up,Number(s.value))
        else down=M.advance(down,Number(s.value))
    }
    onIfaceChanged: { up=null; down=null }
    S.Sensor { id: tx; sensorId: session.prefix+"Upload"; onValueChanged: session.record(this) }
    S.Sensor { id: rx; sensorId: session.prefix+"Download"; onValueChanged: session.record(this) }
}
