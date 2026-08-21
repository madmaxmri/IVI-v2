import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import "../Theme"

Button {
    property string setIcon : ""
    property string setText : ""
    property real radius: implicitHeight/2
    property color iconColor: Styles.buttonText
    property color backgroundColor: Styles.button

    id: control
    implicitHeight: 40
    implicitWidth: 40

    Image {
        id: imageIcon
        z: 1
        visible: setIcon
        anchors.centerIn: parent
        fillMode: Image.PreserveAspectFit
        source: setIcon
        scale: control.pressed ? 0.9 : 1.0
        Behavior on scale { NumberAnimation { duration: 200; } }
    }

    Text {
        z: 1
        anchors.centerIn: parent
        text: setText
        font: control.font
        color: iconColor
        scale: control.pressed ? 0.9 : 1.0
        Behavior on scale { NumberAnimation { duration: 200; } }
    }

    ColorOverlay {
        z:1
        anchors.fill: imageIcon
        source: imageIcon
        color: iconColor  // make image like it lays under red glass
    }

    background: Rectangle {
        anchors.fill: parent
        radius: control.radius
        color: control.backgroundColor
        visible: true

        Behavior on color {
            ColorAnimation {
                duration: 200;
                easing.type: Easing.Linear;
            }
        }
    }

    Rectangle {
        id: mask
        radius: control.radius
        anchors.fill: parent
        visible: false
    }

    OpacityMask {
        anchors.fill: background
        source: background
        maskSource: mask
    }

    MouseArea {
        id: mouseArea
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        cursorShape: Qt.PointingHandCursor
        anchors.fill: parent
    }


}
