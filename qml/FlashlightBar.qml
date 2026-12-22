import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.DBus 2.0

// Flashlight brightness (the sftorch service). Changes are sent while
// dragging, at most every 120 ms, so the light follows the finger.
CompactBar {
    id: root

    iconSource: "image://theme/icon-m-flashlight"
    minimumValue: 1
    maximumValue: 100
    value: 100
    onMoved: {
        root.value = Math.round(newValue)
        sendTimer.restart()
    }

    function refresh() {
        svc.typedCall("State", [], function (json) {
            if (!root.down)
                root.value = JSON.parse(json).brightness
        })
    }

    DBusInterface {
        id: svc
        service: "org.sftorch"
        path: "/org/sftorch"
        iface: "org.sftorch"
    }
    Timer {
        id: sendTimer
        interval: 120
        onTriggered: svc.typedCall("SetBrightness", [{ "type": "i", "value": Math.round(root.value) }])
    }
    onVisibleChanged: if (visible) refresh()
    Component.onCompleted: refresh()
}