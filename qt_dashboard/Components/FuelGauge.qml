import QtQuick

Item {

    property real fuelLevel: 100

    width: 60
    height: 220

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#1e1e1e"
        border.color: "white"
    }

    Rectangle {
        width: parent.width
        height: parent.height * (fuelLevel / 100)
        anchors.bottom: parent.bottom
        radius: 6

        color: fuelLevel < 20 ? "#ff3b3b" : "#00c853"

        Behavior on height {
            NumberAnimation { duration: 300 }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        text: "FUEL"
        color: "white"
        font.pixelSize: 14
    }



}

