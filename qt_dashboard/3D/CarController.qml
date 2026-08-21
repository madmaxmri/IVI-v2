import QtQuick

QtObject {
    id: root

    property bool autoRotate: true
    property real yaw: 0
    property real pitch: -5
    property real roll: 0
    property real scale: 0.6
    property real cameraZ: 310
    property real cameraY: 24
    property real lightBrightness: 28

    function rotateLeft() {
        yaw -= 12
    }

    function rotateRight() {
        yaw += 12
    }

    function reset() {
        yaw = 0
        pitch = -5
        roll = 0
        scale = 0.6
    }

    property Timer rotationTimer: Timer {
        interval: 33
        running: root.autoRotate
        repeat: true
        onTriggered: root.yaw = (root.yaw + 0.18) % 360
    }
}
