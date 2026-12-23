import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.DBus 2.0
import org.nemomobile.lipstick 0.1

// Music level during app calls (the Equalizer's sfeq service), in % of the
// normal music volume: the volume keys set the voices in an app call, this
// sets the music. Shown only while an app call runs. It stays in the menu
// and only folds to zero height (never visible: false), so the menu's grid
// keeps the same items. Asks the service only while the top menu is open.
CompactBar {
    id: root

    property bool inCall
    readonly property bool menuOpen: Lipstick.compositor.topMenuLayer.active

    contentHeight: inCall ? barHeight + Theme.paddingMedium : 0
    opacity: inCall ? 1.0 : 0.0
    enabled: inCall
    iconSource: value > 0 ? "image://theme/icon-m-media-songs" : "image://theme/icon-m-speaker-mute"
    minimumValue: 0
    maximumValue: 100
    value: 100
    onMoved: {
        root.value = Math.round(newValue)
        // at most every 120 ms while dragging (restarting the timer on
        // every move would hold the value back until the finger stops)
        if (!sendTimer.running)
            sendTimer.start()
    }
    onMenuOpenChanged: if (menuOpen) refresh()

    function refresh() {
        svc.typedCall("State", [], function (json) {
            var s
            try { s = JSON.parse(json) } catch (e) { return }
            root.inCall = s.appCall === true
            if (!root.down && s.callMusicLevel >= 0)
                root.value = s.callMusicLevel
        }, function () { root.inCall = false })
    }

    DBusInterface {
        id: svc
        service: "org.sfeq"
        path: "/org/sfeq"
        iface: "org.sfeq"
    }
    Timer {
        id: sendTimer
        interval: 120
        onTriggered: svc.typedCall("SetCallMusic", [{ "type": "i", "value": Math.round(root.value) }])
    }
    Timer {
        interval: 2000
        repeat: true
        running: root.menuOpen
        onTriggered: root.refresh()
    }
}
