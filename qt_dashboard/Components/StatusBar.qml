import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../Theme"

Item {
    id: root

    property string timeText: Qt.formatTime(new Date(), "h:mm AP")
    property string dateText: Qt.formatDate(new Date(), "d MMMM")

    Rectangle {
        anchors.fill: parent
        color: "#0b0b0b"
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 10

        Text {
            text: "4G"
            color: "#aeb0b4"
            font.pixelSize: 11
            font.weight: 700
        }

        Rectangle { width: 1; height: 14; color: "#1c1c1e"; Layout.alignment: Qt.AlignVCenter }

        Text {
            text: "16°"
            color: "#aeb0b4"
            font.pixelSize: 11
            font.weight: 700
        }

        Item { Layout.fillWidth: true }

        Text {
            text: root.dateText
            color: "#aeb0b4"
            font.pixelSize: 11
            font.weight: 700
        }

        Text {
            text: root.timeText
            color: "#e8e8ea"
            font.pixelSize: 11
            font.weight: 800
        }

        Rectangle { width: 1; height: 14; color: "#1c1c1e"; Layout.alignment: Qt.AlignVCenter }

        Text {
            text: "👤"
            color: "#aeb0b4"
            font.pixelSize: 12
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.timeText = Qt.formatTime(new Date(), "h:mm AP")
            root.dateText = Qt.formatDate(new Date(), "d MMMM")
        }
    }
}
