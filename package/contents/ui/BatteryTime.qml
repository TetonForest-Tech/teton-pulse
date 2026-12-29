import QtQuick
import org.kde.plasma.private.battery as Power

Power.BatteryControlModel {
    readonly property real estimate: hasInternalBatteries && !pluggedIn && remainingMsec>0 ? remainingMsec : NaN
    readonly property real charge: hasInternalBatteries ? percent : NaN
}
