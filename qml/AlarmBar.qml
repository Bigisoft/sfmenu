import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.DBus 2.0

// Alarm volume: the profile value clock.alert.volume, separate from the
// ringtone (Sailfish OS sets it to 100 and has no setting for it). The
// alarm still fades in from silence up to this level. It does not go
// below 10%, so an alarm can never be silent by mistake.
CompactBar {
    id: root

    iconSource: "image://theme/icon-m-alarm"
    minimumValue: 10
    maximumValue: 100
    value: 100
    onMoved: {
        root.value = Math.round(newValue)
        sendTimer.restart()
    }

    function refresh() {
        profiled.typedCall("get_value", [{ "type": "s", "value": "general" }, { "type": "s", "value": "clock.alert.volume" }],
                           function (v) { if (!root.down && v !== "") root.value = parseInt(v) })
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
                                                       { "type": "s", "value": String(Math.round(root.value)) }])
    }
    onVisibleChanged: if (visible) refresh()
    Component.onCompleted: refresh()
}