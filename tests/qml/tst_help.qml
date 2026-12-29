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
        metadata: ({website:"https://tetonforest.tech/teton-pulse.html"})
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
            const setup = help.topics[0].sections[0]
            verify(setup.numbered)
            compare(setup.lines.length, 3)
            capture("help")
            findChild(help,"topic0").forceActiveFocus()
            keyClick(Qt.Key_Space)
            compare(help.expanded,-1)
            const alerts = help.topics.findIndex(topic => topic.name === "CPU temperature and alerts")
            verify(alerts > 0)
            for(let i=1;i<help.topics.length;i++) {
                keyClick(Qt.Key_Tab)
                verify(findChild(help,"topic"+i).activeFocus,"Focus "+i+" is "+paper.Window.window.activeFocusItem)
                keyClick(Qt.Key_Return)
                compare(help.expanded,i)
                if(i===alerts) {
                    help.cfg_hot=85
                    verify(help.topics[i].sections.some(section => section.lines.some(line => line.includes("185°F"))))
                    help.cfg_fahrenheit=false
                    verify(help.topics[i].sections.some(section => section.lines.some(line => line.includes("85°C"))))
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
            const scroll = findChild(help, "helpScroll")
            tryVerify(() => {
                const top = site.mapToItem(scroll.contentItem, 0, 0).y
                return top >= 0 && top + site.height <= scroll.availableHeight + 1
            })
            compare(String(site.url),help.metadata.website)
            verify(!findChild(help,"support"))
            capture("help-narrow")
        }
    }
}
