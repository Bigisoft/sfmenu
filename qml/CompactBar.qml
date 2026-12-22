import QtQuick 2.6
import Sailfish.Silica 1.0
import com.jolla.settings 1.0

// One compact top menu slider, Android style: a slim rounded bar with its
// icon inside; the filled part shows the level, the percentage shows while
// it is being dragged. A tap sets the level where it lands; a sideways
// drag follows the finger; an up or down swipe that starts on the bar
// still scrolls the top menu. Press and hold opens the entry's menu
// (go to its settings), like Jolla's sliders.
SettingsControl {
    id: root

    property real value
    property real minimumValue: 0
    property real maximumValue: 100
    property real stepSize: 1
    property string iconSource
    property string valueText: Math.round(fraction * 100) + "%"
    readonly property real fraction: maximumValue > minimumValue
                                     ? Math.max(0, Math.min(1, (value - minimumValue) / (maximumValue - minimumValue)))
                                     : 0
    // the highest value a drag may reach (media volume stops at the
    // hearing safety limit, like Jolla's slider)
    property real dragMaximum: maximumValue
    readonly property bool down: area.dragging
    readonly property real barHeight: Math.round(Theme.itemSizeExtraSmall * 0.85)

    // a new value from the user; the backend applies it
    signal moved(real newValue)

    contentHeight: barHeight + Theme.paddingMedium
    _showPress: false

    function valueAt(x) {
        var f = Math.max(0, Math.min(1, (x - bar.x) / bar.width))
        var v = minimumValue + f * (maximumValue - minimumValue)
        if (stepSize > 0)
            v = minimumValue + Math.round((v - minimumValue) / stepSize) * stepSize
        return Math.max(minimumValue, Math.min(Math.max(dragMaximum, Math.min(value, maximumValue)), v))
    }

    Rectangle {
        id: bar

        x: Theme.horizontalPageMargin
        width: parent.width - 2 * x
        height: root.barHeight
        anchors.verticalCenter: parent.verticalCenter
        radius: height / 2
        color: Theme.rgba(Theme.primaryColor, 0.12)
        clip: true

        Rectangle {
            // never thinner than the bar is high, so the icon always sits
            // in the filled part
            width: Math.max(bar.height, bar.width * root.fraction)
            height: parent.height
            radius: parent.radius
            color: Theme.rgba(Theme.highlightBackgroundColor, area.dragging ? 0.75 : 0.5)
            Behavior on width {
                enabled: !area.dragging
                NumberAnimation { duration: 120 }
            }
        }

        HighlightImage {
            anchors {
                left: parent.left
                leftMargin: (bar.height - width) / 2
                verticalCenter: parent.verticalCenter
            }
            width: Theme.iconSizeSmallPlus
            height: width
            sourceSize { width: width; height: height }
            source: root.iconSource
            highlighted: area.dragging
        }

        Label {
            anchors {
                right: parent.right
                rightMargin: Theme.paddingLarge
                verticalCenter: parent.verticalCenter
            }
            text: root.valueText
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.highlightColor
            opacity: area.dragging ? 1 : 0
            Behavior on opacity { FadeAnimator { duration: 150 } }
        }
    }

    MouseArea {
        id: area

        property real startX
        property real startY
        property bool dragging
        property bool held

        anchors.fill: bar
        enabled: root.enabled && !root.userAccessRestricted

        onPressed: {
            startX = mouse.x
            startY = mouse.y
            dragging = false
            held = false
        }
        onPositionChanged: {
            if (!dragging && Math.abs(mouse.x - startX) > Theme.startDragDistance
                    && Math.abs(mouse.x - startX) > Math.abs(mouse.y - startY)) {
                dragging = true
                preventStealing = true
            }
            if (dragging)
                root.moved(root.valueAt(bar.x + mouse.x))
        }
        onReleased: {
            if (!dragging && !held && Math.abs(mouse.y - startY) < Theme.startDragDistance)
                root.moved(root.valueAt(bar.x + mouse.x))
            dragging = false
            preventStealing = false
        }
        onCanceled: {
            dragging = false
            preventStealing = false
        }
        onPressAndHold: {
            if (!dragging) {
                held = true
                root.openMenu()
            }
        }
    }
}
