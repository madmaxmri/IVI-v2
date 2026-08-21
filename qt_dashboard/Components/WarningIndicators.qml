import QtQuick

Item {
    property string warningType: "none" // none, fuel, engine

    width: 260
    height: 60

    Rectangle {
        anchors.fill: parent
        radius: 12

        color: warningType === "engine" ? "#ff0000" :
               warningType === "fuel" ? "#ff9800" : "transparent"

        Behavior on color {
            ColorAnimation { duration: 200 }
        }
    }

    Text {
        anchors.centerIn: parent
        text: warningType === "engine" ? "ENGINE FAULT" :
              warningType === "fuel" ? "LOW FUEL" : ""
        color: "white"
        font.pixelSize: 18
        font.bold: true
    }
}
