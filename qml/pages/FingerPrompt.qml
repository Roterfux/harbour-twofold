import QtQuick 2.0
import Sailfish.Silica 1.0

// Overlay over the whole page while the app waits for a finger on the sensor
Rectangle {
    id: overlay
    property var app
    anchors.fill: parent
    z: 1000
    color: Theme.rgba("black", 0.75)
    visible: opacity > 0
    opacity: app && app.asking ? 1 : 0
    Behavior on opacity { FadeAnimation {} }

    MouseArea { anchors.fill: parent }    // the page below waits

    Item {
        id: badge
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -Theme.itemSizeLarge
        width: Theme.itemSizeHuge * 1.6
        height: width

        // Ripple going out from the finger
        Rectangle {
            id: ripple
            anchors.centerIn: parent
            width: parent.width * 0.6
            height: width
            radius: width / 2
            color: "transparent"
            border.color: Theme.highlightColor
            border.width: Theme.paddingSmall / 2
            ParallelAnimation {
                running: overlay.visible
                loops: Animation.Infinite
                NumberAnimation { target: ripple; property: "width"; from: badge.width * 0.6
                                  to: badge.width; duration: 1400; easing.type: Easing.OutCubic }
                NumberAnimation { target: ripple; property: "opacity"; from: 0.8; to: 0
                                  duration: 1400 }
            }
        }

        // Disc behind the fingerprint
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 0.6
            height: width
            radius: width / 2
            color: Theme.rgba(Theme.highlightBackgroundColor, 0.25)
            border.color: Theme.highlightColor
            border.width: Theme.paddingSmall / 2
        }

        // The fingerprint: open ridges around a core, drawn so it needs no theme icon
        Canvas {
            id: ridgesCanvas
            anchors.centerIn: parent
            width: parent.width * 0.42
            height: width * 1.2
            property color ink: Theme.highlightColor
            onInkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d")
                c.reset()
                c.strokeStyle = ink
                c.lineCap = "round"
                c.lineWidth = width * 0.05
                c.lineJoin = "round"
                var n = 5, step = width * 0.42 / n
                var cx = width / 2, cy = height * 0.12 + n * step
                // nested arches like a finger tip: [leg length, cut on the left, cut on the right]
                var ridges = [[0.25, 0, 0], [0.55, 0, 0.5], [0.8, 0, 0], [0.95, 0.35, 0], [0.9, 0, 0]]
                for (var i = 0; i < n; i++) {
                    var r = step * (i + 1), leg = height * ridges[i][0] * 0.5
                    var a0 = Math.PI + ridges[i][1], a1 = 2 * Math.PI - ridges[i][2]
                    c.beginPath()
                    if (ridges[i][1] === 0) {
                        c.moveTo(cx - r, cy + leg)
                        c.lineTo(cx - r, cy)
                    }
                    c.arc(cx, cy, r, a0, a1, false)
                    if (ridges[i][2] === 0) c.lineTo(cx + r, cy + leg)
                    c.stroke()
                }
            }
            SequentialAnimation on opacity {
                running: overlay.visible
                loops: Animation.Infinite
                NumberAnimation { to: 0.45; duration: 700; easing.type: Easing.InOutQuad }
                NumberAnimation { to: 1.0; duration: 700; easing.type: Easing.InOutQuad }
            }
        }
    }

    Label {
        anchors { top: badge.bottom; topMargin: Theme.paddingLarge }
        x: Theme.horizontalPageMargin
        width: parent.width - 2 * Theme.horizontalPageMargin
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        font.pixelSize: Theme.fontSizeLarge
        color: Theme.highlightColor
        text: qsTr("Place your finger on the sensor")
    }
}
