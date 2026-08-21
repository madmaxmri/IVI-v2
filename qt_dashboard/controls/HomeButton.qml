import QtQuick
import QtQuick.Controls.Basic
import Qt5Compat.GraphicalEffects
import "../Theme"

RadioButton {
    property string setIcon : ""
    property color foregroundColor: Styles.text
    property real iconSize: Math.max(14, Math.min(width, height) * 0.44)
    property real iconMaxWidth: Math.max(iconSize, Math.min(width, height) * 0.68)

    id: control
    implicitHeight: 42
    implicitWidth: 42
    autoExclusive: false
    indicator: null

    Image {
        id: imageIcon
        readonly property real sourceAspect: implicitHeight > 0 ? implicitWidth / implicitHeight : 1

        z: 1
        visible: control.setIcon.length > 0
        anchors.centerIn: parent
        width: Math.min(control.iconMaxWidth, Math.max(control.iconSize * 0.72, control.iconSize * sourceAspect))
        height: control.iconSize
        fillMode: Image.PreserveAspectFit
        source: control.setIcon
        scale: control.pressed ? 0.9 : 1.0
        Behavior on scale { NumberAnimation { duration: 200; } }
    }

    ColorOverlay {
        z: 2
        anchors.fill: imageIcon
        source: imageIcon
        color: control.foregroundColor
        visible: control.setIcon.length > 0
        scale: imageIcon.scale
    }

    background: Rectangle {
        anchors.fill: parent
        radius: 10
        color: Styles.panel
        visible: true
        border.color: control.checked ? Styles.text : Styles.line
        border.width: 1
        Behavior on color {
            ColorAnimation {
                duration: 50;
                easing.type: Easing.Linear;
            }
        }


    }

    Rectangle {
        id: mask
        radius: 10
        anchors.fill: parent
        visible: false
    }

    OpacityMask {
        anchors.fill: control.background
        source: control.background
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


