import QtQuick
import QtQuick3D

SequentialAnimation {
    id: root
    property Node targetNode
    property int duration: 900
    running: targetNode !== null

    ParallelAnimation {
        NumberAnimation {
            target: root.targetNode
            property: "opacity"
            from: 0
            to: 1
            duration: root.duration
            easing.type: Easing.OutCubic
        }
        Vector3dAnimation {
            target: root.targetNode
            property: "eulerRotation"
            from: Qt.vector3d(-8, -28, 0)
            to: Qt.vector3d(0, 0, 0)
            duration: root.duration
            easing.type: Easing.OutCubic
        }
    }
}
