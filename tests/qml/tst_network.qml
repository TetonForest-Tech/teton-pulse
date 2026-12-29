import QtQuick
import QtTest
import org.kde.kirigami as K
import "../../package/contents/ui" as Pulse
import "../../package/contents/ui/Model.js" as M
Rectangle {
    id: paper
    width: 590; height: 680
    color: K.Theme.backgroundColor
    Pulse.Settings {
        id: editor
        anchors.fill: parent
        cfg_shortPanel: true
        cfg_gaugeCount: 4
        current: 3
        cfg_slotsJson: '[[0,1,0,""],[1,0,1,""],[2,2,2,""],[7,3,0,""]]'
    }
    Rectangle {
        id: strip
        visible: false
        color: K.Theme.backgroundColor
        width: 490; height: 60
        Row {
            anchors.centerIn:parent; spacing:10
            Repeater {
                id: rates
                model:3
                Pulse.Gauge {
                    required property int index
                    side:36; horizontalPanel:true; slotWidth:0; hot:90; fahrenheit:true
                    spec:[20,3,0,"",{layout:index,precision:1,bits:false,iface:"all",second:2}]
                }
            }
        }
    }
    TestCase {
        name:"Network"
        when:windowShown
        function shot(item,file){
            wait(300)
            let done=false
            item.grabToImage(r=>{done=r.saveToFile(file+".png")})
            tryVerify(()=>done)
        }
        function ctl(n) {const obj=findChild(editor,n);verify(!!obj,n);return obj}
        function test_combined(){
            const b=ctl("sensorType")
            b.click()
            const dialog=b.dialog
            tryCompare(dialog,"visible",true)
            const query=findChild(dialog.contentItem,"groupQuery")
            const list=findChild(dialog.contentItem,"groupList")
            tryVerify(()=>query.activeFocus)
            shot(dialog.contentItem.parent,"groups")
            list.forceActiveFocus()
            list.currentIndex=list.model.findIndex(r=>r.heading && r.label==="Network")
            tryVerify(()=>!!list.currentItem)
            if(dialog.expanded==="Network") {
                keyClick(Qt.Key_Return)
                tryCompare(dialog,"expanded","")
                tryVerify(()=>list.currentItem?.modelData.label==="Network")
            }
            keyClick(Qt.Key_Return)
            tryCompare(dialog,"expanded","Network")
            tryVerify(()=>list.activeFocus && list.currentItem?.modelData.label==="Network")
            query.forceActiveFocus()
            query.text="network"
            wait(800)
            verify(dialog.visible)
            compare(list.count,4)
            list.forceActiveFocus()
            list.currentIndex=3
            keyClick(Qt.Key_F)
            verify(M.savedKinds(editor.cfg_favorites).includes(20))
            keyClick(Qt.Key_Return)
            tryCompare(dialog,"visible",false)
            compare(editor.specs[3][0],20)
            compare(editor.cfg_gaugeCount,4)
            compare(M.savedKinds(editor.cfg_recent)[0],20)
            shot(paper,"combined")
            ctl("pairStyle").forceActiveFocus()
            keyClick(Qt.Key_Down)
            compare(editor.specs[3][4].layout,1)
            ctl("rateUnits").forceActiveFocus()
            keyClick(Qt.Key_Down)
            compare(editor.specs[3][4].bits,true)
            ctl("precision").forceActiveFocus()
            keyClick(Qt.Key_Up)
            compare(editor.specs[3][4].precision,2)
            ctl("secondSwatch6").click()
            compare(editor.specs[3][4].second,6)
            verify(!!M.parsePreset(JSON.stringify(M.snapshot(editor))))
            editor.move(3,1)
            compare(editor.specs[1][4].second,6)
            strip.visible=true
            const g=rates.itemAt(0)
            tryVerify(()=>g.valid && g.otherValid,5000)
            compare(g.key,"network/all/upload")
            compare(g.otherKey,"network/all/download")
            tryVerify(()=>g.session.up && g.session.down,5000)
            wait(2400)
            shot(strip,"rates")
            g.showDetails()
            tryVerify(()=>g.popup && g.popup.visible)
            shot(g.popup.contentItem.parent,"traffic")
            g.popup.close()
        }
        function test_usageTemperature_data() {
            return [
                {tag: "CPU", kind: 22, primary: 3, secondary: 5},
                {tag: "GPU", kind: 25, primary: 4, secondary: 6}
            ]
        }
        function test_usageTemperature(data) {
            strip.visible=true
            const g=rates.itemAt(0)
            const original=g.spec
            try {
                const options = M.options(original)
                options.second = data.secondary
                g.spec=[data.kind,1,data.primary,"",options]
                const use=findChild(g,"pairValue0")
                const temp=findChild(g,"pairValue1")
                tryVerify(()=>use.visible && temp.visible && use.contentWidth>0 && temp.contentWidth>0)
                // CPU readings are available on the test host. GPU sensors vary by driver.
                if (data.kind === 22)
                    tryVerify(()=>g.valid && g.otherValid,5000)
                verify(g.valid ? /^[0-9].*%$/.test(use.text) : use.text === "—")
                verify(g.otherValid ? /[0-9]°F$/.test(temp.text) : temp.text === "—")
                compare(use.color, g.valid ? Qt.color(M.colors[data.primary]) : K.Theme.disabledTextColor)
                compare(temp.color, Qt.color(M.colors[data.secondary]))
                for(const value of [use,temp]){
                    verify(value.width>=g.width-1)
                    verify(value.contentWidth<=value.width)
                    compare(value.horizontalAlignment,Text.AlignHCenter)
                }
            } finally {
                g.spec=original
            }
        }
        function test_formatting(){
            const loc=Qt.locale()
            compare(M.scaled(1500000,false,1),(1.5).toLocaleString(loc,"f",1)+" MB/s")
            compare(M.scaled(1500000,true,2),(12).toLocaleString(loc,"f",2)+" Mb/s")
            compare(M.scaled(0,false,0),"0 B/s")
            compare(M.scaled(NaN,false,1),"—")
        }
        function test_pairs(){
            const g=rates.itemAt(0)
            for(let k=21;k<=27;k++){
                g.spec=[k,3,0,""]
                wait(400)
                compare(g.paired,k<=25)
                verify(!g.label.includes("undefined") && !g.label.includes("NaN"))
            }
        }
    }
}
