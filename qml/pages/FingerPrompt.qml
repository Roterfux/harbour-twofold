import QtQuick 2.0
import Sailfish.Silica 1.0

// Shown while the app waits for a finger on the sensor
Column {
    property var app
    width: parent.width
    spacing: Theme.paddingMedium
    visible: app.asking

    Image {
        anchors.horizontalCenter: parent.horizontalCenter
        source: "image://theme/icon-l-fingerprint"
        SequentialAnimation on opacity {
            running: app.asking
            loops: Animation.Infinite
            NumberAnimation { to: 0.3; duration: 700 }
            NumberAnimation { to: 1.0; duration: 700 }
        }
    }
    Label {
        x: Theme.horizontalPageMargin
        width: parent.width - 2 * Theme.horizontalPageMargin
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        color: Theme.highlightColor
        text: qsTr("Place your finger on the sensor")
    }
}
