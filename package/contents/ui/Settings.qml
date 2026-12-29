import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

Editor {
    id: page
    title: qsTr("Gauges")
    selectable: true
    property int dragFrom: -1
    property int dragTo: -1
    property real pointerY: 0
    property var undo: null
    property string afterRemoval: ""
    function undoRemoval() {
        if(!undo || afterRemoval!==JSON.stringify(M.snapshot(page))) return
        M.keys.forEach(k=>page["cfg_"+k]=undo[k])
        undo=null
    }
    function update(row,key,value) {
        if(key===0 || key===3) cfg_limits=M.replaced(cfg_limits,row,0)
        const copy=M.slots(cfg_slotsJson)
        if(key===0) copy[row].length=4
        copy[row][key]=value
        cfg_slotsJson=JSON.stringify(copy)
    }
    function setSensor(row,kind,token="",custom="") {
        const copy=M.slots(cfg_slotsJson)
        const s=copy[row]
        if(s[0]!==kind || M.selector(s)!==token || s[3]!==custom)
            cfg_limits=M.replaced(cfg_limits,row,0)
        copy[row]=[kind,s[1],s[2],custom]
        if(token) copy[row].push(token)
        cfg_slotsJson=JSON.stringify(copy)
    }
    function option(row,key,value) {
        const spec=specs[row]
        const o=M.options(spec)
        o[key]=value
        if(M.configurable(spec[0]) && M.validOptions(o)) update(row,4,o)
    }
    function setWidth(row,value) {
        if(value>0) cfg_manualWidths=M.replaced(cfg_manualWidths,row,value)
        else if(Number(cfg_widths.split(",")[row])) cfg_manualWidths=M.replaced(cfg_manualWidths,row,cfg_widths.split(",")[row])
        const copy=cfg_widths.split(",")
        copy[row]=value
        cfg_widths=copy.join(",")
    }
    function move(from,to) {
        if(from===to || to<0 || to>=cfg_gaugeCount) return
        const order=M.reordered([0,1,2,3,4,5],from,to)
        cfg_slotsJson=JSON.stringify(M.reordered(specs,from,to))
        cfg_widths=M.reordered(cfg_widths.split(","),from,to).join(",")
        cfg_manualWidths=M.reordered(cfg_manualWidths.split(","),from,to).join(",")
        cfg_limits=M.reordered(cfg_limits.split(","),from,to).join(",")
        cfg_hiddenMask=M.movedMask(cfg_hiddenMask,from,to)
        current=order.indexOf(current)
    }
    function toggle(row) {
        if(shown.length===1 && shown.includes(row)) return
        cfg_hiddenMask^=1<<row
    }
    function remove(row) {
        if(cfg_gaugeCount<=1 || (shown.length===1 && shown.includes(row))) return
        undo=M.snapshot(page)
        current=-1
        move(row,cfg_gaugeCount-1)
        cfg_gaugeCount--
        cfg_hiddenMask&=(1<<cfg_gaugeCount)-1
        const fresh=M.slots(cfg_slotsJson)
        fresh[cfg_gaugeCount]=M.defaults[cfg_gaugeCount].slice()
        cfg_slotsJson=JSON.stringify(fresh)
        cfg_widths=M.replaced(cfg_widths,cfg_gaugeCount,0)
        cfg_manualWidths=M.replaced(cfg_manualWidths,cfg_gaugeCount,46)
        cfg_limits=M.replaced(cfg_limits,cfg_gaugeCount,0)
        afterRemoval=JSON.stringify(M.snapshot(page))
        focusRow(Math.min(row,cfg_gaugeCount-1))
    }
    function focusRow(row,edit=false) {
        Qt.callLater(function() {
            const item=rows.itemAt(row)
            if(item) { item.focusControl(edit); reveal(item) }
        })
    }
    function reveal(item) {
        if(!item) return
        const top=item.mapToItem(stack,0,0).y
        const bottom=top+Math.min(item.height,view.height)
        view.contentY=Math.max(0,Math.min(top,Math.max(view.contentY,bottom-view.height)))
    }
    onCurrentChanged: Qt.callLater(function(){if(current>=0) reveal(rows.itemAt(current))})
    Connections {
        target: page.Window.window
        function onActiveFocusItemChanged() {
            const item=page.Window.window?.activeFocusItem
            for(let p=item;p;p=p.parent) {
                if(p===stack) { page.reveal(item); break }
            }
        }
    }
    function dragAt(y) {
        pointerY=y
        const pos=y+view.contentY
        let target=dragFrom
        for(let i=0;i<rows.count;i++) {
            const row=rows.itemAt(i)
            if(pos>=row.y && pos<row.y+row.height) target=i
        }
        dragTo=pos<0 ? 0 : pos>=stack.height ? rows.count-1 : target
    }
    function finishDrag(commit) {
        const from=dragFrom, to=dragTo
        dragFrom=dragTo=-1
        if(commit && from>=0) { move(from,to); focusRow(to) }
    }
    Timer {
        interval: 35
        running: page.dragFrom>=0
        repeat: true
        onTriggered: {
            const edge=K.Units.gridUnit
            const direction=page.pointerY<edge ? -1 : page.pointerY>view.height-edge ? 1 : 0
            if(!direction) return
            view.contentY=Math.max(0,Math.min(view.contentHeight-view.height,view.contentY+direction*K.Units.mediumSpacing))
            page.dragAt(page.pointerY)
        }
    }
    Flickable {
        id: view
        enabled: !page.damaged
        Layout.fillHeight: true
        Layout.fillWidth: true
        Layout.leftMargin: K.Units.largeSpacing
        Layout.rightMargin: K.Units.largeSpacing
        Layout.bottomMargin: K.Units.largeSpacing
        contentWidth: width
        contentHeight: stack.height
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        C.ScrollBar.vertical: C.ScrollBar { id: bar }
        Column {
            id: stack
            x: bar.mirrored && bar.visible ? bar.width+K.Units.smallSpacing : 0
            width: view.width-(bar.visible ? bar.width+K.Units.smallSpacing : 0)
            Repeater {
                id: rows
                model: Math.max(1,Math.min(6,page.cfg_gaugeCount))
                GaugeRow {
                    required property int index
                    width: stack.width
                    editor: page
                    viewport: view
                    position: index
                }
            }
            Item {
                width: stack.width
                visible: page.cfg_gaugeCount<6
                height: add.implicitHeight+2*K.Units.largeSpacing
                C.Button {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !!page.undo && page.afterRemoval===JSON.stringify(M.snapshot(page))
                    icon.name: "edit-undo-symbolic"
                    text: qsTr("Undo removal")
                    onClicked: page.undoRemoval()
                }
                C.Button {
                    id: add
                    objectName: "add"
                    anchors.verticalCenter: parent.verticalCenter
                    icon.name: "list-add-symbolic"
                    text: qsTr("Add gauge")
                    onClicked: {
                        if(page.cfg_gaugeCount>=6) return
                        page.cfg_hiddenMask&=~(1<<page.cfg_gaugeCount)
                        page.cfg_gaugeCount++
                        page.current=page.cfg_gaugeCount-1
                        page.focusRow(page.current,true)
                    }
                }
            }
        }
    }
}
