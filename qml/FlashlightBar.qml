import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.DBus 2.0
import org.nemomobile.lipstick 0.1

// Flashlight brightness (the sftorch service), shown only while the light
// is on. It stays in the menu and only folds to zero height (never
// visible: false), so the menu's grid keeps the same items. Asks the
// service only while the top menu is open. Changes are sent while
// dragging, at most every 120 ms, so the light follows the finger. Sliding
// (or tapping) down to 0 % turns the light off and keeps the brightness it
// had before, for the next time it is turned on.
CompactBar {
    id: root

    property bool lit
    property int before: 100 // brightness when the drag started
    readonly property bool menuOpen: Lipstick.compositor.topMenuLayer.active

    contentHeight: lit ? barHeight + Theme.paddingMedium : 0
    opacity: lit ? 1.0 : 0.0
    enabled: lit
    iconSource: "image://theme/icon-m-flashlight"
    minimumValue: 0
    maximumValue: 100
    value: 100
    onMoved: {
        if (!root.down && newValue < 1) { // a tap at the left end
            root.before = root.value
            root.value = 0
            turnOff()
            return
        }
        root.value = Math.round(newValue)
        // at most every 120 ms while dragging (restarting the timer on
        // every move would hold the value back until the finger stops)
        if (!sendTimer.running)
            sendTimer.start()
    }
    onMenuOpenChanged: if (menuOpen) refresh()
    onDownChanged: {
        if (down)
            before = Math.max(1, value)
        else if (value < 1)
            turnOff()
    }

    function turnOff() {
        sendTimer.stop()
        var keep = Math.max(1, root.before)
        svc.typedCall("SetBrightness", [{ "type": "i", "value": keep }])
        if (root.lit)
            svc.typedCall("Toggle", [])
        root.lit = false
        root.value = keep
    }

    function refresh() {
        svc.typedCall("State", [], function (json) {
            var s
            try { s = JSON.parse(json) } catch (e) { return }
            root.lit = s.on === true
            if (!root.down)
                root.value = s.brightness
        }, function () { root.lit = false })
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
        // at 0 % while dragging: dimmest, until the finger lifts
        onTriggered: svc.typedCall("SetBrightness", [{ "type": "i", "value": Math.max(1, Math.round(root.value)) }])
    }
    // the flashlight switch sits in the same menu: follow it while open
    Timer {
        interval: 700
        repeat: true
        running: root.menuOpen
        onTriggered: root.refresh()
    }
    Component.onCompleted: refresh()
}
