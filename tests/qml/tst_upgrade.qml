import QtQuick
import QtTest
import "../../package/contents/ui" as Onyx
Item {
    width:520; height:500
    Onyx.Settings {
        id: editor
        anchors.fill:parent
        cfg_gaugeCount:2
        cfg_fahrenheit:false
        cfg_alerts:false
        cfg_hot:81
        cfg_gap:23
        cfg_widths:"53,70,42,0,0,0"
        cfg_slotsJson:'[[9,0,4,""],[0,1,5,""],[2,2,3,""],[1,0,6,""],[6,5,0,""],[7,5,5,""]]'
    }
    TestCase {
        name:"PreviousSettings"
        when:windowShown
        function test_preserve(){
            const before=editor.cfg_slotsJson
            compare(editor.shown,[0,1])
            verify(!editor.monitoring)
            editor.move(1,0)
            compare(editor.cfg_widths,"70,53,42,0,0,0")
            editor.move(0,1)
            compare(editor.cfg_slotsJson,before)
            compare(editor.cfg_widths,"53,70,42,0,0,0")
            compare(editor.cfg_gap,23)
            compare(editor.cfg_hot,81)
            verify(!editor.cfg_alerts && !editor.cfg_fahrenheit)
            editor.cfg_gaugeCount=3
            compare(editor.specs[2],[2,2,3,""])
            editor.toggle(2)
            compare(editor.shown,[0,1])
            editor.move(2,1)
            compare(editor.shown,[0,2])
            compare(editor.cfg_widths,"53,42,70,0,0,0")
        }
    }
}
