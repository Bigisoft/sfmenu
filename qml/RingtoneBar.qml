import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.Ngf 1.0
import org.nemomobile.systemsettings 1.0

// Ringtone volume (profile value 0 to 100, as in Settings > Sounds). At 0
// the phone switches to the silent profile, like Jolla's slider. While the
// bar is dragged the ringtone plays so the level can be heard.
CompactBar {
    id: root

    iconSource: value > 0 ? "image://theme/icon-m-incoming-call" : "image://theme/icon-m-speaker-mute"
    minimumValue: 0
    maximumValue: 100
    value: profile.profile === "silent" ? 0 : profile.ringerVolume
    onMoved: {
        profile.ringerVolume = Math.round(value)
        profile.profile = value > 0 ? "general" : "silent"
    }
    onDownChanged: if (down) playDelay.restart(); else feedback.stop()

    ProfileControl { id: profile }
    NonGraphicalFeedback { id: feedback; event: "ringtone" }
    Timer {
        id: playDelay
        interval: 600
        onTriggered: if (root.down) feedback.play()
    }
}