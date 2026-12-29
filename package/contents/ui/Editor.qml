import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K
import "Model.js" as M

ConfigPage {
    id: page
    readonly property bool damaged: !M.parsePreset(JSON.stringify(M.snapshot(page)))
    readonly property var specs: M.slots(cfg_slotsJson)
    readonly property var shown: M.visibleRows(Math.max(1,Math.min(6,cfg_gaugeCount)),cfg_hiddenMask)
    readonly property bool monitoring: shown.some(i=>[2,22].includes(specs[i][0]))
    property Hardware hardware: Hardware {
        active: page.specs.slice(0,page.cfg_gaugeCount).some(s=>[18,19].includes(M.family(s[0])))
    }
    property int current: -1
    property bool selectable: false
    function gaugeColor(slot) {
        if(desktop) return desktopPreview.gaugeColor(slot)
        const index=shown.indexOf(slot)
        const gauge=index>=0 && index<dials.count ? dials.itemAt(index) : null
        return gauge ? gauge.tint : M.colors[specs[slot][2]]
    }
    function restoreDefaults() {
        if(!M.parsePreset(JSON.stringify(M.snapshot(page)))) cfg_recovery=JSON.stringify(M.snapshot(page))
        cfg_recent="[]"
        cfg_favorites="[]"
        cfg_manualWidths="46,46,46,46,46,46"
        cfg_limits="0,0,0,0,0,0"
        cfg_gaugeCount=3
        cfg_hiddenMask=0
        cfg_gaugeFont=0
        cfg_gap=10
        cfg_showNames=false
        cfg_desktopNames=true
        cfg_arrangement=1
        cfg_widths="0,0,0,0,0,0"
        cfg_slotsJson="[]"
        cfg_fahrenheit=true
        cfg_alerts=true
        cfg_hot=90
        current=-1
    }
    readonly property bool showCaptions: cfg_showNames && !cfg_shortPanel
    FontMetrics { id: smallMetrics; font: K.Theme.smallFont }
    FontMetrics { id: metrics; font: K.Theme.defaultFont }
    C.Label {
        Layout.fillWidth: true
        Layout.leftMargin: K.Units.largeSpacing
        Layout.rightMargin: K.Units.largeSpacing
        wrapMode: Text.Wrap
        visible: page.damaged
        text: qsTr("Some saved settings are invalid. This preview uses fallback values. Copy the original data in Presets before resetting in Layout.")
    }
    Rectangle {
        id: tray
        readonly property int inset: K.Units.largeSpacing
        readonly property int diameter: Math.ceil(Math.max(K.Units.gridUnit*4,metrics.height*4.3))
        Layout.fillWidth: true
        Layout.leftMargin: inset
        Layout.rightMargin: inset
        Layout.topMargin: 0
        Layout.preferredHeight: page.desktop ? desktopPreview.implicitHeight : diameter+2*inset+(page.showCaptions ? smallMetrics.height+inset : 0)+(strip.width+2*inset>scroll.width ? scrollBar.implicitHeight+K.Units.smallSpacing : 0)
        radius: K.Units.cornerRadius
        color: K.Theme.alternateBackgroundColor
        border.color: Qt.alpha(K.Theme.textColor,0.12)
        DesktopView {
            id: desktopPreview
            anchors.fill: parent
            visible: page.desktop
            active: page.desktop
            previewMode: true
            hardware: page.hardware
            specs: page.specs
            fontChoice: page.cfg_gaugeFont
            limits: page.cfg_limits
            shown: page.shown
            names: page.cfg_desktopNames
            arrangement: page.cfg_arrangement
            gap: M.gapFor(page.cfg_gap)
            hot: page.cfg_hot
            fahrenheit: page.cfg_fahrenheit
            selection: page.selectable ? page.current : -1
            onChosen: slot => { if(page.selectable) page.current=slot }
        }
        Flickable {
            visible: !page.desktop
            id: scroll
            anchors.fill: parent
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentWidth: Math.max(width,strip.implicitWidth+2*tray.inset)
            contentHeight: height
            C.ScrollBar.horizontal: C.ScrollBar { id: scrollBar; policy: C.ScrollBar.AsNeeded }
            function reveal() {
                const active=dials.itemAt(page.shown.indexOf(page.current))
                if(!active) return
                const start=strip.x+active.x-tray.inset
                const end=start+active.width+2*tray.inset
                contentX=Math.max(0,Math.min(start,Math.max(contentX,end-width)))
            }
            Connections {
                target: page
                function onCurrentChanged() { Qt.callLater(scroll.reveal) }
                function onShownChanged() { Qt.callLater(scroll.reveal) }
            }
            Row {
                id: strip
                x: Math.max(tray.inset,(scroll.width-width)/2)
                y: tray.inset
                spacing: M.gapFor(page.cfg_gap)
                Repeater {
                    id: dials
                    onItemAdded: (index,item) => { if(page.selectable) Qt.callLater(scroll.reveal) }
                    model: page.desktop ? 0 : page.shown.length
                    PreviewDial {
                        required property int index
                        readonly property int slot: page.shown[index] ?? 0
                        side: tray.diameter
                        horizontalPanel: !page.vertical
                        slotWidth: page.vertical ? 0 : Number(page.cfg_widths.split(",")[slot]) || 0
                        upper: Number(page.cfg_limits.split(",")[slot]) || 0
                        hardware: page.hardware
                        spec: page.specs[slot]
                        fahrenheit: page.cfg_fahrenheit
                        hot: page.cfg_hot
                        fontChoice: page.cfg_gaugeFont
                        compact: page.cfg_shortPanel || page.vertical
                        selected: page.selectable && page.current===slot
                        C.Label {
                            visible: page.showCaptions
                            anchors.top: parent.bottom
                            anchors.topMargin: K.Units.largeSpacing
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            font: K.Theme.smallFont
                            text: M.shortNames[parent.spec[0]]
                        }
                        TapHandler {
                            enabled: page.selectable
                            onTapped: page.current=parent.slot
                        }
                    }
                }
            }
        }
    }
}
