import QtQuick 2.0
import Sailfish.Silica 1.0
import "file:///usr/share/jolla-settings/pages/sounds" as Stock

// Settings > Sounds and feedback: Jolla's own page, unchanged, with the
// alarm volume slider added right under the media volume slider.
// sfmenu-apply points the Sounds entry at this file; Jolla's page is loaded
// from its own file, so OS updates to it apply as usual. If the page no
// longer has the expected layout, nothing is added and it shows as it is.
Stock.SoundsPage {
    id: page

    // the page's content Column (the one holding the PageHeader) and the
    // index of its last slider (media volume: ringtone, then media)
    function findColumn(item, depth) {
        if (!item || depth > 6)
            return null
        var kids = item.children // undefined for non-visual objects
        if (!kids)
            return null
        var header = false, last = -1
        for (var i = 0; i < kids.length; i++) {
            var n = String(kids[i])
            if (n.indexOf("PageHeader_QMLTYPE") === 0)
                header = true
            else if (n.indexOf("Slider_QMLTYPE") === 0 || n.indexOf("VolumeSlider_QMLTYPE") === 0)
                last = i
        }
        if (header)
            return last >= 0 ? { column: item, index: last } : null
        for (var j = 0; j < kids.length; j++) {
            var r = findColumn(kids[j], depth + 1)
            if (r)
                return r
        }
        return null
    }

    Component.onCompleted: {
        var at = findColumn(page, 0)
        if (!at)
            return
        var comp = Qt.createComponent("AlarmVolumeSlider.qml")
        if (comp.status !== Component.Ready)
            return
        var slider = comp.createObject(at.column, { "width": Qt.binding(function () { return at.column.width }) })
        if (!slider)
            return
        // a Column lays out its children in order: move the ones after the
        // media volume slider behind the new one
        var kids = at.column.children, after = []
        for (var i = at.index + 1; i < kids.length; i++)
            if (kids[i] !== slider)
                after.push(kids[i])
        for (var k = 0; k < after.length; k++) {
            after[k].parent = null
            after[k].parent = at.column
        }
    }
}
