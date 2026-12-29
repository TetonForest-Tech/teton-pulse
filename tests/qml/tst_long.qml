import QtQuick
import QtTest
import org.kde.kirigami as K
import "../../package/contents/ui" as Onyx
Rectangle {
    id: panel
    width: 530; height:104
    color:K.Theme.backgroundColor
    Row {
        id: line
        anchors.centerIn:parent
        spacing:12
        Repeater {
            model:5
            Onyx.PreviewDial {
                required property int index
                spec:[11,index===2?2:0,index,"onyx-test/missing"]
                side:78; slotWidth:78; numberSize:13
                selected:false; fahrenheit:true;hot:90
            }
        }
    }
    TestCase {
        name:"Values"
        when:windowShown
        function test_values(){
            wait(150)
            const units=["%","GiB","°F","RPM",""]
            const nums=["100","128","212","1,2000","—"]
            for(let i=0;i<5;i++) {
                const item=line.children[i]
                item.numeric=nums[i]
                item.suffix=units[i]
            }
            wait(150)
            for(let i=0;i<5;i++) {
                const n=findChild(line.children[i],"number")
                verify(n.contentWidth<=n.width+1)
                verify(n.contentHeight<=n.height+1)
            }
            let done=false
            panel.grabToImage(function(r){done=r.saveToFile("values.png")})
            tryVerify(()=>done,1000)
        }
    }
}
