import QtQuick
import QtTest
import "../../package/contents/ui" as Pulse

Item {
    width: 580; height: 560
    Pulse.SensorPicker { id: picker }
    SignalSpy { id: selections; target: picker; signalName: "picked" }
    QtObject {
        id: sensorPreferences
        property string cfg_favorites: "[]"
        property string cfg_recent: "[]"
    }
    Pulse.GroupPicker { id: groups; editor: sensorPreferences; kind: 0 }
    SignalSpy { id: groupSelections; target: groups; signalName: "selected" }
    TestCase {
        name: "SensorSearch"
        when: windowShown
        function test_groupKeyboard() {
            groups.open()
            const query = findChild(groups.contentItem, "groupQuery")
            const list = findChild(groups.contentItem, "groupList")
            tryVerify(() => query.activeFocus)
            keyClick(Qt.Key_Down)
            tryVerify(() => list.activeFocus && list.currentItem?.modelData.label === "CPU")

            keyClick(Qt.Key_Return)
            tryCompare(groups, "expanded", "")
            tryVerify(() => list.activeFocus && list.currentItem?.modelData.label === "CPU")
            keyClick(Qt.Key_Space)
            tryCompare(groups, "expanded", "CPU")
            tryVerify(() => list.activeFocus && list.currentItem?.modelData.label === "CPU")

            keyClick(Qt.Key_Down)
            tryVerify(() => list.currentItem?.modelData.key === 0)
            keyClick(Qt.Key_F)
            tryCompare(sensorPreferences, "cfg_favorites", "[0]")
            tryVerify(() => list.activeFocus && list.currentItem?.modelData.key === 0)
            compare(list.model[0].label, "Favorites")
            keyClick(Qt.Key_F)
            tryCompare(sensorPreferences, "cfg_favorites", "[]")
            tryVerify(() => list.activeFocus && list.currentItem?.modelData.key === 0)
            compare(list.model[0].label, "CPU")

            keyClick(Qt.Key_Down)
            tryVerify(() => list.currentItem?.modelData.key === 5)
            keyClick(Qt.Key_Return)
            tryCompare(groups, "visible", false)
            compare(groupSelections.count, 1)
            compare(groupSelections.signalArguments[0][0], 5)
            compare(sensorPreferences.cfg_recent, "[5]")
        }
        function test_typing() {
            picker.open()
            const input=findChild(picker.contentItem,"query")
            const results=findChild(picker.contentItem,"results")
            tryVerify(()=>input.activeFocus && results.count>0)
            keyClick(Qt.Key_C)
            wait(1500)
            compare(selections.count,0)
            verify(picker.visible && input.activeFocus)
            keyClick(Qt.Key_P)
            keyClick(Qt.Key_U)
            compare(input.text,"cpu")
            wait(1200)
            verify(picker.visible && input.activeFocus)
            keyClick(Qt.Key_Backspace)
            compare(input.text,"cp")
            input.text="cpu/all/usage"
            tryCompare(results,"count",1)
            tryVerify(()=>results.currentItem && results.currentItem.ready)
            wait(800)
            compare(selections.count,0)
            keyClick(Qt.Key_Return)
            tryCompare(picker,"visible",false)
            compare(selections.count,1)
            compare(selections.signalArguments[0][0],"cpu/all/usage")
        }
    }
}
