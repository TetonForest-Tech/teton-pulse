import QtQuick
import QtQuick.Controls as C
import QtTest
import org.kde.kirigami as K
import "../../package/contents/ui" as Onyx
Rectangle {
    id: paper
    color: K.Theme.backgroundColor
    width:560; height:540
    Onyx.Settings {
        id: page
        anchors.fill:parent
        cfg_gap: 15
        cfg_gaugeCount: 4
        cfg_slotsJson: "[[0,0,2,\"\"],[1,0,1,\"\"],[2,2,2,\"\"],[9,3,1,\"\"],[6,5,4,\"\"],[7,5,5,\"\"]]"
    }
    TestCase {
        name: "Gauges"
        when: windowShown
        function ctl(id) {const o=findChild(page,id);verify(!!o,id);return o}
        function capture(file) {
            let done=false
            paper.grabToImage(function(r){ done=r.saveToFile(file) })
            tryVerify(()=>done,1000)
        }
        function test_a() {
            wait(1450)
            compare(page.cfg_gap,15)
            compare(page.specs[0][2],2)
            compare(page.specs[3][2],1)
            compare(page.cfg_hiddenMask,0)
            compare(page.cfg_widths,"0,0,0,0,0,0")
            compare(page.cfg_alerts,true)
            compare(page.cfg_hot,90)
            compare(page.cfg_fahrenheit,true)
            compare(page.shown.length,4)
            capture("closed.png")
            ctl("move0").forceActiveFocus()
            keyClick(Qt.Key_Tab)
            verify(ctl("eye0").activeFocus)
            keyClick(Qt.Key_Tab)
            verify(ctl("edit0").activeFocus)
            keyClick(Qt.Key_Tab)
            keyClick(Qt.Key_Tab)
            keyClick(Qt.Key_Tab)
            verify(ctl("edit1").activeFocus)
            keyClick(Qt.Key_Space)
            compare(page.current,1)
            wait(300)
            capture("expanded.png")
            ctl("swatch4").forceActiveFocus()
            keyClick(Qt.Key_Space)
            compare(page.specs[1][2],4)
            page.setWidth(1,99)
            ctl("move1").forceActiveFocus()
            keyClick(Qt.Key_Up)
            compare(page.specs[0][0],1)
            compare(page.cfg_widths.split(",")[0],"99")
            wait(100)
            keyClick(Qt.Key_Down)
            compare(page.specs[1][0],1)
            page.current=-1
            wait(120)
            const h=ctl("move0")
            mouseDrag(h,h.width/2,h.height/2,0,87,Qt.LeftButton)
            wait(150)
            compare(page.specs[2][0],0)
            ctl("eye3").forceActiveFocus()
            keyClick(Qt.Key_Space)
            compare(page.shown.length,3)
            page.toggle(1)
            page.toggle(0)
            page.remove(2)
            page.toggle(2)
            compare(page.shown.length,1)
            compare(page.cfg_gaugeCount,4)
            verify(!ctl("eye2").enabled)
            page.current=2
            wait(100)
            verify(!ctl("remove").enabled)
            page.restoreDefaults()
            page.cfg_gaugeCount=1
            wait(100)
            ctl("add").forceActiveFocus()
            keyClick(Qt.Key_Space)
            compare(page.cfg_gaugeCount,2)
            wait(100)
            ctl("remove").forceActiveFocus()
            keyClick(Qt.Key_Space)
            compare(page.cfg_gaugeCount,1)
            capture("one.png")
            page.cfg_gaugeCount=6
            page.current=5
            wait(200)
            capture("six.png")
            verify(!ctl("add").visible)
            page.current=-1
            page.cfg_slotsJson=JSON.stringify([[0,0,2,""],[1,0,1,""],[2,2,2,""],[9,3,1,""],[11,0,4,"onyx-test/missing"],[7,5,5,""]])
            wait(300)
            capture("missing.png")
        }
    }
}
