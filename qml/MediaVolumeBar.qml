import QtQuick 2.6
import Sailfish.Silica 1.0
import org.nemomobile.lipstick 0.1

// Media volume, in the same steps as the volume keys. A drag stops at the
// hearing safety limit while it is in force, like Jolla's slider.
CompactBar {
    iconSource: volume.volume > 0 ? "image://theme/icon-m-speaker-on" : "image://theme/icon-m-speaker-mute"
    minimumValue: 0
    maximumValue: volume.maximumVolume
    dragMaximum: volume.restrictedVolume !== volume.maximumVolume ? volume.restrictedVolume : volume.maximumVolume
    value: volume.volume
    onMoved: volume.volume = Math.round(newValue)

    VolumeControl { id: volume }
}