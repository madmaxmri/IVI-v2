import QtQuick
import "../Theme"

Item {
    id: root

    property var navigationState: null

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        anchors.bottomMargin: 24
        radius: 18
        color: Styles.panel
        border.color: Styles.line
        clip: true

        MapPanel {
            anchors.fill: parent
            anchors.margins: 16
            navigationState: root.navigationState
        }
    }
}
