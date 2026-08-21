import QtQuick
import "../Theme"

Item {
    id: root
    implicitWidth: 130
    implicitHeight: 22

    property real percent: Math.max(0, Math.min(100, (clusterController.range / 420.0) * 100.0))

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Styles.panelAlt
        border.color: Styles.line
        border.width: 1
    }

    Rectangle {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 2
        height: parent.height - 4
        width: Math.max(8, (parent.width - 4) * (root.percent / 100.0))
        radius: height / 2
        color: clusterController.charging ? "#1f8f68" : Styles.text
        opacity: clusterController.charging ? 0.95 : 0.72

        Behavior on width { NumberAnimation { duration: 250 } }
    }

    Text {
        anchors.centerIn: parent
        text: `${root.percent.toFixed(0)}%`
        color: Styles.text
        font.pixelSize: 11
        font.weight: 700
    }
}
