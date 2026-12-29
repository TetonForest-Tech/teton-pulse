import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.plasma.plasma5support as Support

ColumnLayout {
    id: test
    property bool available: false
    property string status
    readonly property string check: "test -x /usr/bin/notify-send"
    Support.DataSource {
        id: service
        engine: "executable"
        connectedSources: []
        Component.onCompleted: connectSource(test.check)
        onNewData: function(command,data) {
            disconnectSource(command)
            const success=data["exit code"]===0
            if(command===test.check) {
                test.available=success
                test.status=success ? "" : qsTr("Install notify-send to enable notifications.")
            } else test.status=success ? qsTr("Test sent. Check desktop notifications.") : qsTr("Could not send the test. Check your notification service.")
        }
    }
    C.Button {
        text: qsTr("Send test notification")
        enabled: test.available
        onClicked: service.connectSource("/usr/bin/notify-send -a 'Teton Pulse' -i temperature-high 'Teton Pulse' 'Test notification. Your CPU alert settings have not changed.'")
    }
    C.Label { Layout.fillWidth: true; wrapMode: Text.Wrap; visible: text.length>0; text: test.status }
}
