import QtQuick
import QtTest
import org.kde.kirigami as K
import "../../package/contents/ui" as Pulse
import "../../package/contents/ui/Model.js" as M

Rectangle {
    id: paper
    width: 560; height: 540
    color: K.Theme.backgroundColor
    Pulse.Settings { id: editor; anchors.fill: parent }
    Pulse.Presets { id: presets; anchors.fill: parent; visible: false }
    Pulse.Gauge {
        id: dial
        visible: false
        spec: [0,0,2,""]
        side: 46; slotWidth: 0; fahrenheit: true; hot: 90
    }
    TestCase {
        name: "Release"
        when: windowShown
        function capture(file) {
            wait(250)
            let done=false
            paper.grabToImage(r=>{done=r.saveToFile(file+".png")})
            tryVerify(()=>done)
        }
        function test_editor() {
            editor.current=0
            editor.setWidth(0,90)
            const fit=findChild(editor,"fitPanel")
            fit.forceActiveFocus()
            keyClick(Qt.Key_Space)
            compare(editor.cfg_widths.split(",")[0],"0")
            keyClick(Qt.Key_Space)
            compare(editor.cfg_widths.split(",")[0],"90")
            editor.update(0,2,5)
            const before=M.snapshot(editor)
            editor.remove(0)
            compare(editor.specs[2][0],2)
            editor.undoRemoval()
            compare(M.snapshot(editor),before)
            editor.current=0
            findChild(editor,"browse").click()
            const picker=findChild(editor,"browse").dialog
            tryCompare(picker,"visible",true)
            wait(1600)
            let done=false
            picker.contentItem.grabToImage(r=>{done=r.saveToFile("sensors.png")})
            tryVerify(()=>done)
            const query=findChild(picker.contentItem,"query")
            query.text="cpu/all/usage"
            const results=findChild(picker.contentItem,"results")
            tryCompare(results,"count",1)
            tryVerify(()=>results.currentItem && results.currentItem.ready)
            query.forceActiveFocus()
            keyClick(Qt.Key_Return)
            tryCompare(picker,"visible",false)
            compare(editor.specs[0][3],"cpu/all/usage")

            editor.current=-1
            editor.cfg_slotsJson="broken"
            verify(editor.damaged)
            editor.restoreDefaults()
            verify(editor.cfg_recovery.includes("broken"))
            verify(!editor.damaged)
        }
        function test_presets() {
            editor.visible=false
            presets.visible=true
            const code=findChild(presets,"presetText")
            code.text="malformed"
            verify(!presets.incoming)
            const legacy=M.snapshot(editor)
            delete legacy.gaugeFont
            compare(M.parsePreset(JSON.stringify(legacy)).gaugeFont,0)
            legacy.gaugeFont=4
            verify(!M.parsePreset(JSON.stringify(legacy)))
            editor.cfg_gaugeFont=3
            editor.cfg_hot=82
            editor.cfg_gaugeCount=4
            editor.update(3,0,16)
            presets.copy(JSON.stringify(M.snapshot(editor)))
            code.clear()
            code.paste()
            compare(code.text,JSON.stringify(M.snapshot(editor)))
            compare(presets.cfg_hot,90)
            verify(!!presets.incoming)
            wait(700)
            capture("presets")
            presets.usePreset()
            compare(presets.cfg_hot,82)
            compare(presets.cfg_gaugeFont,3)
            compare(presets.cfg_slotsJson,editor.cfg_slotsJson)
            presets.visible=false
            dial.visible=true
            dial.forceActiveFocus()
            keyClick(Qt.Key_Return)
            tryVerify(()=>dial.popup && dial.popup.visible)
            wait(200)
            let done=false
            dial.popup.contentItem.grabToImage(r=>{done=r.saveToFile("details.png")})
            tryVerify(()=>done)
            keyClick(Qt.Key_Escape)
        }
    }
}
