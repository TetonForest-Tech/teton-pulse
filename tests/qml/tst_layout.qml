import QtQuick
import QtTest
import org.kde.plasma.plasmoid
import QtQuick.Controls as C
import org.kde.kirigami as K
import "../../package/contents/ui" as Onyx
Rectangle {
    id: paper
    color: K.Theme.backgroundColor
    width:560; height:440
    Loader { id: loader; anchors.fill:parent }
    TestCase {
        name:"LayoutAndAlerts"
        when:windowShown
        function ctl(id) {const o=findChild(loader.item,id);verify(!!o,id);return o}
        function capture(file) {
            wait(180)
            let done=false
            paper.grabToImage(function(r){done=r.saveToFile(file+".png")})
            tryVerify(()=>done,1000)
        }
        function loadPage(file) {
            loader.setSource("../../package/contents/ui/"+file+".qml",{
                cfg_gap:15,cfg_gaugeCount:4,cfg_slotsJson:'[[0,0,2,""],[1,0,1,""],[2,2,2,""],[9,3,1,""],[6,5,4,""],[7,5,5,""]]'
            })
            tryCompare(loader,"status",Loader.Ready)
            return loader.item
        }
        function test_layout(){
            const p=loadPage("PanelLayout")
            p.cfg_shortPanel=true
            wait(1100)
            compare(ctl("spacing").currentIndex,2)
            verify(!ctl("names").enabled)
            capture("layout")
            const size=ctl("gaugeFont")
            compare(size.currentIndex,0)
            size.forceActiveFocus()
            for(let i=1;i<=3;i++) {
                keyClick(Qt.Key_Down)
                compare(p.cfg_gaugeFont,i)
            }
            p.cfg_shortPanel=false
            ctl("names").forceActiveFocus()
            keyClick(Qt.Key_Space)
            verify(p.cfg_showNames)
            capture("names")
            ctl("units").forceActiveFocus()
            keyClick(Qt.Key_Down)
            compare(p.cfg_fahrenheit,false)
            compare(p.cfg_hot,90)
            ctl("spacing").forceActiveFocus()
            keyClick(Qt.Key_Up)
            compare(p.cfg_gap,10)
            ctl("defaults").forceActiveFocus()
            keyClick(Qt.Key_Space)
            tryCompare(ctl("confirmReset"),"visible",true)
            compare(p.cfg_gaugeCount,4)
            keyClick(Qt.Key_Escape)
            tryCompare(ctl("confirmReset"),"visible",false)
            compare(p.cfg_gaugeCount,4)
            ctl("confirmReset").open()
            ctl("confirmReset").reset()
            compare(p.cfg_gaugeCount,3)
            compare(p.cfg_gaugeFont,0)
            verify(!p.cfg_showNames)
            verify(p.cfg_fahrenheit)
        }
        function test_alerts(){
            const p=loadPage("Alerts")
            wait(1200)
            const field=ctl("threshold")
            compare(field.value,194)
            capture("alerts")
            for(let i=60;i<=100;i++) {
                p.cfg_hot=i
                p.cfg_fahrenheit=false
                compare(field.value,i)
                p.cfg_fahrenheit=true
                compare(field.value,Math.round(i*1.8+32))
                compare(p.cfg_hot,i)
            }
            p.cfg_hot=90
            field.forceActiveFocus()
            keyClick(Qt.Key_Up)
            compare(p.cfg_hot,91)
            compare(field.value,196)
            p.cfg_fahrenheit=false
            compare(field.value,91)
            keyClick(Qt.Key_Down)
            compare(p.cfg_hot,90)
            capture("alertsC")
            ctl("notify").forceActiveFocus()
            keyClick(Qt.Key_Space)
            verify(!p.cfg_alerts)
            verify(field.enabled)
            capture("off")
        }
    }
}
