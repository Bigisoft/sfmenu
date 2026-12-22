import QtQuick 2.6
import Sailfish.Silica 1.0
import org.nemomobile.systemsettings 1.0

// Screen brightness (same setting as Jolla's brightness slider).
CompactBar {
    iconSource: "image://theme/icon-m-display"
    minimumValue: 1
    maximumValue: display.maximumBrightness
    value: display.brightness
    onMoved: display.brightness = Math.round(newValue)

    DisplaySettings { id: display }
}