import QtQuick

Item {
    id: root
    property Item target: parent
    property int duration: 320
    property real distance: 18
    property bool running: true

    function restart() {
        yAnimation.restart()
        opacityAnimation.restart()
    }

    ParallelAnimation {
        running: root.running && root.target !== null
        NumberAnimation {
            id: yAnimation
            target: root.target
            property: "y"
            from: root.target ? root.target.y + root.distance : 0
            to: root.target ? root.target.y : 0
            duration: root.duration
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            id: opacityAnimation
            target: root.target
            property: "opacity"
            from: 0
            to: 1
            duration: root.duration
            easing.type: Easing.OutCubic
        }
    }
}
