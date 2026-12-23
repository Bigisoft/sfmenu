import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Silica.private 1.0
import Nemo.DBus 2.0

// Alarm volume slider for Settings > Sounds and feedback (SoundsPage.qml
// puts it under the media volume): the profile value clock.alert.volume,
// separate from the ringtone (Sailfish OS keeps it at 100 and has no
// setting for it). The alarm still fades in from silence up to this level.
// It does not go below 10 %, so an alarm can never be silent by mistake.
Slider {
    id: slider

    label: "Alarm volume"
    minimumValue: 10
    maximumValue: 100
    stepSize: 1
    value: 100
    // the same value label, size and spacing as the stock volume sliders
    // on this page (VolumeSliderController.qml)
    height: implicitHeight + valueLabel.height + Theme.paddingSmall
    // at most every 150 ms while dragging, and the final value on release
    onValueChanged: if (down && !sendTimer.running) sendTimer.start()
    onDownChanged: if (!down) sendTimer.restart()

    function refresh() {
        profiled.typedCall("get_value", [{ "type": "s", "value": "general" }, { "type": "s", "value": "clock.alert.volume" }],
                           function (v) { if (!slider.down && v !== "") slider.value = parseInt(v) })
    }

    DBusInterface {
        id: profiled
        service: "com.nokia.profiled"
        path: "/com/nokia/profiled"
        iface: "com.nokia.profiled"
    }
    Timer {
        id: sendTimer
        interval: 150
        onTriggered: profiled.typedCall("set_value", [{ "type": "s", "value": "general" },
                                                       { "type": "s", "value": "clock.alert.volume" },
                                                       { "type": "s", "value": String(Math.round(slider.value)) }])
    }
    SliderValueLabel {
        id: valueLabel
        parent: slider
        slider: slider
        text: Math.round(slider.value) + "%"
        scale: slider.pressed ? Theme.fontSizeLarge / Theme.fontSizeMedium : 1.0
        font.pixelSize: Theme.fontSizeMedium
    }

    Component.onCompleted: refresh()
}
