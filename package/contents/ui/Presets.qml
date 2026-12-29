import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

ConfigPage {
    id: page
    title: qsTr("Presets")
    readonly property var incoming: M.parsePreset(code.text)
    readonly property string current: JSON.stringify(M.snapshot(page))
    property string result
    function suggest(kinds) {
        const data=M.snapshot(page)
        const slots=M.slots("[]")
        kinds.forEach((kind,i)=>slots[i]=[kind,[0,1,2,0,5,5][i],i,""])
        data.slotsJson=JSON.stringify(slots)
        data.gaugeCount=kinds.length
        data.hiddenMask=0
        data.widths="0,0,0,0,0,0"
        data.limits="0,0,0,0,0,0"
        data.manualWidths="46,46,46,46,46,46"
        code.text=JSON.stringify(data)
    }
    function usePreset() {
        const data=incoming
        if(!data) return
        if(!M.parsePreset(current)) cfg_recovery=current
        M.keys.forEach(k=>page["cfg_"+k]=data[k])
        result=qsTr("Preset loaded. Choose Apply to save or Cancel to discard.")
    }
    function copy(data) {
        code.text=data
        code.selectAll()
        code.copy()
        result=qsTr("Copied. Paste into another widget or save in a text file.")
    }
    C.ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.margins: K.Units.largeSpacing
        Layout.topMargin: 0
        contentWidth: availableWidth
        clip: true
        ColumnLayout {
            width: parent.width
            spacing: K.Units.mediumSpacing
            C.Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: qsTr("Copy this widget’s settings or paste a preset below. Presets include alert settings and may contain device IDs.")
            }
            Flow {
                Layout.fillWidth: true
                spacing: K.Units.mediumSpacing
                C.Button {
                    text: qsTr("Copy settings")
                    icon.name: "edit-copy-symbolic"
                    onClicked: page.copy(page.current)
                }
                C.Button {
                    text: qsTr("Paste")
                    icon.name: "edit-paste-symbolic"
                    enabled: code.canPaste
                    onClicked: { code.selectAll(); code.paste() }
                }
                C.Button {
                    visible: page.cfg_recovery!==""
                    text: qsTr("Copy backup")
                    onClicked: page.copy(page.cfg_recovery)
                }
            }
            Flow {
                Layout.fillWidth: true
                spacing: K.Units.mediumSpacing
                C.Button { text: qsTr("Essentials"); onClicked: page.suggest([0,1,2]) }
                C.Button { text: qsTr("Laptop"); onClicked: page.suggest([0,1,2,16,17]) }
                C.Button { text: qsTr("Workstation"); onClicked: page.suggest([0,1,2,12,14,15]) }
            }
            C.CheckBox {
                id: showCode
                text: qsTr("Show preset text")
            }
            C.TextField {
                visible: showCode.checked
                maximumLength: 32767
                id: code
                objectName: "presetText"
                Layout.fillWidth: true
                Layout.maximumWidth: 260
                placeholderText: qsTr("Paste preset text")
                Accessible.name: placeholderText
                onTextChanged: { page.result=""; cursorPosition=0 }
            }
            C.Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: page.result || (!code.text ? qsTr("No settings change until you load a preset.") :
                    !page.incoming ? qsTr("Invalid or incompatible preset. Settings unchanged.") :
                    qsTr("%1 gauges · %2 · %3").arg(page.incoming.gaugeCount)
                    .arg(page.incoming.fahrenheit ? "°F" : "°C")
                    .arg(page.incoming.alerts ? qsTr("Alerts at %1").arg(M.degrees(page.incoming.hot,page.incoming.fahrenheit)+(page.incoming.fahrenheit ? "°F" : "°C")) : qsTr("Alerts off")))
            }
            DesktopView {
                id: sample
                hardware: Hardware {
                    active: sample.active && sample.shown.some(i=>[18,19].includes(M.family(sample.specs[i][0])))
                }
                visible: !!page.incoming
                Layout.fillWidth: true
                Layout.preferredHeight: implicitHeight
                previewMode: true
                active: visible
                specs: M.slots(page.incoming?.slotsJson || "[]")
                shown: M.visibleRows(page.incoming?.gaugeCount || 1,page.incoming?.hiddenMask || 0)
                names: true
                arrangement: 2
                gap: 10
                limits: page.incoming?.limits || ""
                hot: page.incoming?.hot || 90
                fahrenheit: page.incoming?.fahrenheit ?? true
            }
            C.Label {
                visible: !!page.incoming
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: qsTr("Visible readings on this device. A dash means unavailable. To replace a sensor, load the preset, apply it and open Gauges → Edit → Browse sensors.")
            }
            C.Button {
                objectName: "loadPreset"
                text: qsTr("Load preset")
                enabled: !!page.incoming && page.current!==code.text
                onClicked: page.usePreset()
            }
        }
    }
}
