import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

Editor {
    id: page
    title: "Gauges"
    selectable: true
    property int dragFrom: -1
    property int dragTo: -1
    property real pointerY: 0
    function update(row,key,value) {
        const copy=M.slots(cfg_slotsJson)
        copy[row][key]=value
        cfg_slotsJson=JSON.stringify(copy)
    }
    function setWidth(row,value) {
        const copy=cfg_widths.split(",")
        copy[row]=value
        cfg_widths=copy.join(",")
    }
    function move(from,to) {
        if(from===to || to<0 || to>=cfg_gaugeCount) return
        const order=M.reordered([0,1,2,3,4,5],from,to)
        cfg_slotsJson=JSON.stringify(M.reordered(specs,from,to))
        cfg_widths=M.reordered(cfg_widths.split(","),from,to).join(",")
        cfg_hiddenMask=M.movedMask(cfg_hiddenMask,from,to)
        current=order.indexOf(current)
    }
    function toggle(row) {
        if(shown.length===1 && shown.includes(row)) return
        cfg_hiddenMask^=1<<row
    }
    function remove(row) {
        if(cfg_gaugeCount<=1 || (shown.length===1 && shown.includes(row))) return
        current=-1
        move(row,cfg_gaugeCount-1)
        cfg_gaugeCount--
        cfg_hiddenMask&=(1<<cfg_gaugeCount)-1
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
            width: view.width-(bar.visible ? bar.width+K.Units.smallSpacing : 0)
            Repeater {
                id: rows
                model: page.cfg_gaugeCount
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
                    id: add
                    objectName: "add"
                    anchors.verticalCenter: parent.verticalCenter
                    icon.name: "list-add-symbolic"
                    text: "Add gauge"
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
