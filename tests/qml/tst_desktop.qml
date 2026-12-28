import QtQuick
import QtQuick.Controls as C
import QtTest
import org.kde.kirigami as K
import org.kde.plasma.plasmoid
import org.kde.plasma.core as Core
import "../../package/contents/ui" as Onyx

Rectangle {
    id: paper
    width:560; height:540
    color: K.Theme.backgroundColor
    Onyx.PanelLayout {
        id: other
        visible:false
        anchors.fill:parent
        placement:Core.Types.Horizontal
        cfg_gap:15
        cfg_gaugeCount:4
    }
    Onyx.PanelLayout {
        id: page
        placement:Core.Types.Planar
        anchors.fill:parent
        cfg_gap:15
        cfg_gaugeCount:4
        cfg_slotsJson:'[[0,0,2,""],[1,0,1,""],[2,2,2,""],[9,3,1,""],[6,5,4,""],[7,5,5,""]]'
    }
    Rectangle {
        id: sample
        color:K.Theme.backgroundColor
        width:420; height:300
        visible:false
        Onyx.DesktopView {
            id: desk
            anchors.fill:parent
            active:sample.visible
            specs:page.specs
            shown:page.shown
            names:page.cfg_desktopNames
            arrangement:page.cfg_arrangement
            gap:page.cfg_gap
            hot:page.cfg_hot
            fahrenheit:page.cfg_fahrenheit
        }
    }
    Loader { id: gaugeEditor; anchors.fill:parent }
    TestCase {
        name:"Desktop"
        when:windowShown
        function ctl(id) {const o=findChild(page,id); verify(!!o,id);return o}
        function shot(item,file) {
            wait(200)
            let done=false
            item.grabToImage(function(r){done=r.saveToFile(file+".png")})
            tryVerify(()=>done,1000)
        }
        function test_placementControls(){
            page.visible=false
            gaugeEditor.setSource("../../package/contents/ui/Settings.qml", {placement:Core.Types.Planar, current:0})
            tryCompare(gaugeEditor,"status",Loader.Ready)
            let editor=gaugeEditor.item
            wait(150)
            const fit=findChild(editor,"fitPanel")
            const style=findChild(editor,"styleBox")
            verify(!fit.visible)
            verify(style.visible)
            editor.cfg_arrangement=2
            verify(!style.visible)
            editor.placement=Core.Types.Vertical
            verify(!fit.visible)
            verify(style.visible)
            editor.placement=Core.Types.Horizontal
            verify(fit.visible)
            gaugeEditor.active=false
        }
        function test_arrangements(){
            wait(1400)
            verify(page.desktop)
            verify(page.cfg_desktopNames)
            compare(page.cfg_arrangement,1)
            verify(!other.desktop)
            verify(!other.cfg_showNames)
            verify(!findChild(other,"arrangement").visible)
            verify(ctl("names").checked)
            shot(paper,"desktop-layout")
            ctl("arrangement").forceActiveFocus()
            keyClick(Qt.Key_Down)
            compare(page.cfg_arrangement,2)
            verify(!ctl("spacing").visible)
            verify(!ctl("names").visible)
            shot(paper,"desktop-list-layout")
            keyClick(Qt.Key_Up)
            keyClick(Qt.Key_Up)
            compare(page.cfg_arrangement,0)
            verify(ctl("names").visible)
            verify(ctl("spacing").visible)
            ctl("units").forceActiveFocus()
            keyClick(Qt.Key_Down)
            verify(!page.cfg_fahrenheit)
            verify(other.cfg_fahrenheit)
            ctl("names").forceActiveFocus()
            keyClick(Qt.Key_Space)
            verify(!page.cfg_desktopNames)
            verify(!other.cfg_showNames)
            page.cfg_fahrenheit=true
            page.cfg_desktopNames=true
            sample.visible=true
            sample.height=135
            wait(1300)
            shot(sample,"row")
            page.cfg_arrangement=1
            sample.height=285
            shot(sample,"grid")
            page.cfg_arrangement=2
            sample.height=145
            shot(sample,"list")
            for(let n of [1,6]) {
                page.cfg_gaugeCount=n
                for(let mode of [0,1,2]) {
                    page.cfg_arrangement=mode
                    sample.width=Math.max(410,desk.minimumWidth)
                    sample.height=desk.implicitHeight
                    wait(150)
                    shot(sample,"mode"+mode+"-"+n)
                    compare(desk.count,n)
                }
            }
            compare(other.cfg_gaugeCount,4)
            sample.visible=false
        }
    }
}
