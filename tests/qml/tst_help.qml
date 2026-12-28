import QtQuick
import QtTest
import org.kde.kirigami as K
import "../../package/contents/ui" as Onyx

Rectangle {
    id: paper
    width: 560
    height: 510
    color: K.Theme.backgroundColor
    Onyx.Help {
        id: help
        anchors.fill: parent
        metadata: ({website:"https://tetonforest.tech/onyx.html",bugReportUrl:"https://tetonforest.tech/onyx-support"})
    }
    TestCase {
        name: "Help"
        when: windowShown
        function capture(file) {
            wait(180)
            let done=false
            paper.grabToImage(r=>{done=r.saveToFile(file+".png")})
            tryVerify(()=>done)
        }
        function test_help() {
            compare(help.expanded,0)
            capture("help")
            findChild(help,"topic0").forceActiveFocus()
            keyClick(Qt.Key_Space)
            compare(help.expanded,-1)
            for(let i=1;i<5;i++) {
                keyClick(Qt.Key_Tab)
                verify(findChild(help,"topic"+i).activeFocus,"Focus "+i+" is "+paper.Window.window.activeFocusItem)
                keyClick(Qt.Key_Return)
                compare(help.expanded,i)
                if(i===3) {
                    help.cfg_hot=85
                    verify(help.topics[i].body.includes("185°F"))
                    help.cfg_fahrenheit=false
                    verify(help.topics[i].body.includes("85°C"))
                    help.cfg_fahrenheit=true
                    help.cfg_hot=90
                    capture("help-alerts")
                }
            }
            paper.height=300
            paper.width=372
            keyClick(Qt.Key_Tab)
            const site=findChild(help,"website")
            verify(site.activeFocus)
            compare(String(site.url),help.metadata.website)
            keyClick(Qt.Key_Tab)
            const support=findChild(help,"support")
            verify(support.activeFocus)
            compare(String(support.url),help.metadata.bugReportUrl)
            capture("help-narrow")
        }
    }
}
