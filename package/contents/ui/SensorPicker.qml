import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import org.kde.ksysguard.sensors as S

C.Dialog {
    id: picker
    parent: C.Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(32*K.Units.gridUnit,(parent?.width || 600)-2*K.Units.largeSpacing)
    height: Math.min(25*K.Units.gridUnit,(parent?.height || 500)-2*K.Units.largeSpacing)
    modal: true
    title: qsTr("Detected sensors")
    signal picked(string key)
    standardButtons: C.Dialog.Cancel
    onOpened: { query.clear(); query.forceActiveFocus() }
    contentItem: ColumnLayout {
        RowLayout {
            Layout.fillWidth: true
            K.SearchField {
                id: query
                objectName: "query"
                // Filtering must never commit the highlighted sensor after a typing pause.
                autoAccept: false
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                placeholderText: qsTr("Search by device, unit or ID")
                Keys.onDownPressed: results.forceActiveFocus()
                onAccepted: results.choose()
            }
            C.Button {
                icon.name: "view-refresh-symbolic"
                text: qsTr("Refresh hardware")
                onClicked: {
                    catalog.active=false
                    catalog.active=Qt.binding(()=>picker.visible)
                    query.forceActiveFocus()
                }
            }
        }
        Loader { id: catalog; active: picker.visible; sourceComponent: Catalog {} }
        C.Label {
            visible: !results.count
            text: qsTr("No matching sensors")
        }
        ListView {
            id: results
            objectName: "results"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            activeFocusOnTab: true
            model: (catalog.item?.items || []).filter(x=>(x.name+" "+x.id).toLowerCase().includes(query.text.trim().toLowerCase()))
            onCountChanged: if(count) currentIndex=0
            function choose() { if(currentItem?.ready) currentItem.click() }
            Keys.onReturnPressed: choose()
            Keys.onEnterPressed: choose()
            Keys.onSpacePressed: choose()
            C.ScrollBar.vertical: C.ScrollBar { id: scrollbar }
            delegate: C.ItemDelegate {
                id: row
                required property var modelData
                required property int index
                readonly property string groupName: modelData.name.split(" · ")[0]
                readonly property bool firstInGroup: index===0 || results.model[index-1]?.name.split(" · ")[0]!==groupName
                width: results.width-scrollbar.width
                highlighted: ListView.isCurrentItem
                activeFocusOnTab: false
                S.Sensor { id: live; enabled: true; sensorId: row.modelData.id }
                readonly property bool ready: live.value!=null && live.value!=="" && isFinite(Number(live.value))
                Accessible.name: modelData.name+" "+reading.text+" "+modelData.id
                onClicked: { if(!ready) return; picker.picked(modelData.id); picker.close() }
                contentItem: RowLayout {
                    ColumnLayout {
                        Layout.fillWidth: true
                        C.Label { visible: row.firstInGroup; text: row.groupName; font.weight: Font.DemiBold; textFormat: Text.PlainText }
                        C.Label { Layout.fillWidth: true; text: row.modelData.name.split(" · ").slice(1).join(" · ") || row.modelData.name; elide: Text.ElideMiddle; textFormat: Text.PlainText }
                        C.Label { Layout.fillWidth: true; text: row.modelData.id; font: K.Theme.smallFont; elide: Text.ElideMiddle; textFormat: Text.PlainText }
                    }
                    C.Label { id: reading; text: row.ready ? live.formattedValue : "—"; textFormat: Text.PlainText }
                }
            }
        }
    }
}
