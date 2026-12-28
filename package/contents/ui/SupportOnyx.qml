import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import org.kde.kirigami as K

ConfigPage {
    id: page
    spacing: K.Units.largeSpacing
    Item { Layout.fillHeight:true }
    K.Icon { source:"utilities-system-monitor"; Layout.preferredWidth:52; Layout.preferredHeight:52; Layout.alignment:Qt.AlignHCenter }
    K.Heading { text:"Onyx System Monitor"; level:1; Layout.alignment:Qt.AlignHCenter }
    C.Label { text:"Chris Fairfield  ·  Teton Forest Technologies"; Layout.alignment:Qt.AlignHCenter }
    K.Separator { Layout.fillWidth:true }
    C.Label {
        Layout.fillWidth:true
        wrapMode:Text.Wrap
        horizontalAlignment:Text.AlignHCenter
        text:"Onyx is free. Optional donations help fund development and hardware testing. Every feature is available to everyone."
    }
    C.Button {
        id: donate
        Layout.alignment:Qt.AlignHCenter
        text:"Donate · Preview"
        icon.name:"love"
        onClicked:preview.open()
    }
    C.Label { text:"Local test only. No payments are processed."; opacity:0.75; Layout.alignment:Qt.AlignHCenter }
    Item { Layout.fillHeight:true }
    C.Dialog {
        id: preview
        title:"Support Onyx"
        modal:true
        anchors.centerIn:parent
        width:Math.min(page.width,380)
        standardButtons:C.Dialog.Close
        contentItem:C.Label {
            wrapMode:Text.Wrap
            text:"Thank you for supporting Onyx! A public release can open the publisher’s donation page here. This preview stays on your computer."
        }
    }
}
