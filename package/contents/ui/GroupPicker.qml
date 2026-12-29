import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

C.Dialog {
    id: dialog
    required property var editor
    required property int kind
    signal selected(int sensor)
    parent: C.Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(28*K.Units.gridUnit,(parent?.width || 580)-2*K.Units.largeSpacing)
    height: Math.min(32*K.Units.gridUnit,(parent?.height || 560)-2*K.Units.largeSpacing)
    title: qsTr("Choose a sensor")
    modal: true
    standardButtons: C.Dialog.Cancel
    property string expanded: ""
    readonly property var favorites: M.savedKinds(editor.cfg_favorites)
    readonly property var recent: M.savedKinds(editor.cfg_recent)
    readonly property var sections: [
        {name:qsTr("Favorites"),kinds:favorites,icon:"starred-symbolic"},
        {name:qsTr("Recently used"),kinds:recent,icon:"document-open-recent-symbolic"}
    ].concat(M.groups)
    onOpened: {
        query.clear()
        expanded=M.groups.find(g=>g.kinds.includes(kind))?.name || ""
        query.forceActiveFocus()
        Qt.callLater(()=>list.positionViewAtIndex(Math.max(0,list.model.findIndex(r=>r.key===kind)),ListView.Contain))
    }
    // Changing the model destroys the initiating delegate. Restore focus from the dialog.
    function toggleGroup(name, open) {
        expanded=open ? "" : name
        list.currentIndex=list.model.findIndex(r=>r.label===name && r.heading)
        list.forceActiveFocus()
    }
    function toggleFavorite(k, favorite) {
        editor.cfg_favorites=JSON.stringify(favorite ? favorites.filter(x=>x!==k) : favorites.concat(k))
        list.currentIndex=Math.max(0,list.model.findIndex(x=>x.key===k))
        list.forceActiveFocus()
    }
    function pick(k) {
        editor.cfg_recent=JSON.stringify([k].concat(recent.filter(x=>x!==k)).slice(0,5))
        selected(k)
        close()
    }
    function rows(filter) {
        const result=[]
        for(const group of sections) {
            if(!group.kinds.length || (filter && !M.groups.includes(group))) continue
            const matches=group.kinds.filter(k=>(group.name+" "+M.names[k]+" "+M.ids[k]+" "+M.shortNames[k]).toLowerCase().includes(filter))
            if(!matches.length) continue
            const open=!!filter || expanded===group.name
            result.push({heading:true,label:group.name,open,icon:group.icon,count:matches.length})
            if(open) for(const k of matches) result.push({heading:false,label:M.names[k],key:k})
        }
        return result
    }
    contentItem: ColumnLayout {
        K.SearchField {
            id: query
            objectName: "groupQuery"
            Layout.fillWidth: true
            Layout.maximumWidth: 260
            autoAccept: false
            placeholderText: qsTr("Search sensors or groups")
            Keys.onDownPressed: list.forceActiveFocus()
            onAccepted: {
                const first=list.model.find(r=>!r.heading)
                if(first && text.trim()) dialog.pick(first.key)
            }
        }
        C.Label { visible: !list.count; text: qsTr("No matching sensors") }
        ListView {
            id: list
            objectName: "groupList"
            Layout.fillWidth: true
            Layout.fillHeight: true
            activeFocusOnTab: true
            clip: true
            model: dialog.rows(query.text.trim().toLowerCase())
            onModelChanged: currentIndex=0
            C.ScrollBar.vertical: C.ScrollBar { id: scroll }
            Keys.onReturnPressed: currentItem?.activate()
            Keys.onEnterPressed: currentItem?.activate()
            Keys.onSpacePressed: currentItem?.activate()
            Keys.onPressed: event=>{
                if(event.key===Qt.Key_F && currentItem && !currentItem.modelData.heading) {
                    currentItem.star()
                    event.accepted=true
                }
            }
            delegate: C.ItemDelegate {
                id: row
                required property var modelData
                required property int index
                readonly property bool favorite: dialog.favorites.includes(modelData.key)
                width: list.width-scroll.width
                activeFocusOnTab: false
                highlighted: (list.activeFocus && ListView.isCurrentItem) || (!list.activeFocus && modelData.key===dialog.kind)
                Accessible.name: modelData.label
                Accessible.description: modelData.heading ? "" : qsTr("Press F to toggle favorite")
                function activate() {
                    if(!modelData.heading) { dialog.pick(modelData.key); return }
                    if(query.text.trim()) return
                    dialog.toggleGroup(modelData.label,modelData.open)
                }
                function star() {
                    dialog.toggleFavorite(modelData.key,favorite)
                }
                onClicked: activate()
                contentItem: RowLayout {
                    spacing: K.Units.mediumSpacing
                    K.Icon {
                        visible: row.modelData.heading
                        source: row.modelData.icon || ""
                        fallback: "utilities-system-monitor"
                        implicitWidth: K.Units.iconSizes.smallMedium
                        implicitHeight: implicitWidth
                    }
                    C.Label {
                        Layout.leftMargin: row.modelData.heading ? 0 : K.Units.gridUnit*1.5
                        Layout.fillWidth: true
                        text: row.modelData.label
                        font.weight: row.modelData.heading ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }
                    C.Label { visible: row.modelData.heading; text: row.modelData.count || "" }
                    K.Icon {
                        visible: row.modelData.heading
                        source: row.modelData.open ? "go-down-symbolic" : "go-next-symbolic"
                        implicitWidth: K.Units.iconSizes.small
                        implicitHeight: implicitWidth
                    }
                    C.ToolButton {
                        visible: !row.modelData.heading
                        activeFocusOnTab: false
                        icon.name: row.favorite ? "starred-symbolic" : "non-starred-symbolic"
                        Accessible.name: row.favorite ? qsTr("Remove from favorites") : qsTr("Add to favorites")
                        C.ToolTip.text: Accessible.name+" (F)"
                        C.ToolTip.visible: hovered
                        onClicked: row.star()
                    }
                }
            }
        }
    }
}
