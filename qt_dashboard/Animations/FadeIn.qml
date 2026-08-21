import QtQuick

Item {
    id: root
    property Item target: parent
    property int duration: 260
    property real from: 0
    property real to: 1
    property bool running: true

    function restart() {
        animation.restart()
    }

    NumberAnimation {
        id: animation
        target: root.target
        property: "opacity"
        from: root.from
        to: root.to
        duration: root.duration
        easing.type: Easing.OutCubic
        running: root.running && root.target !== null
    }
}
