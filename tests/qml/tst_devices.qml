import QtQuick
import QtTest
import "../../package/contents/ui" as Pulse
import "../../package/contents/ui/Model.js" as M
Item {
    width:580; height:620
    Pulse.Settings {
        id: editor
        anchors.fill:parent
        current:0
        cfg_slotsJson:'[[18,0,2,""],[19,2,1,"","max"],[2,2,2,""]]'
    }
    QtObject { id: fixture; property var readings: [] }
    Pulse.Gauge {
        id: dial
        hardware: fixture
        spec:[18,0,2,"","max"]
        side: 54; slotWidth:0; hot:90; fahrenheit:true
    }
    TestCase {
        name:"Devices"
        when:windowShown
        function test_choices(){
            const box=findChild(editor,"device")
            verify(box.visible)
            compare(box.currentIndex,0)
            box.forceActiveFocus()
            keyClick(Qt.Key_Down)
            compare(editor.specs[0][4],"max")
            const before=M.snapshot(editor)
            editor.move(0,1)
            compare(editor.specs[1][4],"max")
            editor.move(1,0)
            compare(M.snapshot(editor),before)
            verify(!!M.parsePreset(JSON.stringify(before)))
            editor.setSensor(0,19,"id:lmsensors/nvme-pci-ffff/temp1")
            tryCompare(findChild(editor,"device"),"currentText","Saved device unavailable")
            const pin=editor.cfg_slotsJson
            editor.hardware.refresh()
            tryCompare(editor.hardware,"scanning",false,6000)
            compare(editor.cfg_slotsJson,pin)
            editor.setSensor(0,19)
            compare(findChild(editor,"device").currentIndex,0)
        }
        function test_readings(){
            const a={kind:18,id:"board/fan1",label:"CPU fan",value:2200,maximum:4400,token:"id:board/fan1"}
            const b={kind:18,id:"board/fan2",label:"GPU fan",value:1300,maximum:5000,token:"id:board/fan2"}
            fixture.readings=[a,b]
            compare(dial.key,a.id)
            compare(dial.ratio,0.5)
            dial.sample(Date.now())
            fixture.readings=[a,Object.assign({},b,{value:3500})]
            compare(dial.key,b.id)
            compare(dial.ratio,0.7)
            verify(dial.samples.length>0)
            compare(dial.rawReading,"3500 RPM")
            dial.upper=7000
            compare(dial.ratio,0.5)
            dial.spec=[18,0,2,"",a.token]
            compare(dial.key,a.id)
            fixture.readings=[b]
            verify(!dial.valid)
            fixture.readings=[a,b]
            compare(dial.val,2200)
            dial.spec=[19,2,2,"","max"]
            fixture.readings=[{kind:19,id:"diskA",value:48},{kind:19,id:"diskB",value:54}]
            compare(dial.key,"diskB")
            compare(dial.rawReading,"54 °C")
            compare(dial.label,"129°F")
            fixture.readings=[]
            verify(!dial.valid)
        }
    }
}
