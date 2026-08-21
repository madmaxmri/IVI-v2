import QtQuick

Item {
    id: root

    signal finished()

    property int duration: 2200

    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    Image {
        id: splashImage
        anchors.fill: parent
        source: "qrc:/assets/lock/cR.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0
        scale: 1.08
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.16
    }

    Column {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 58
        anchors.bottomMargin: 52
        spacing: 10

        Text {
            text: "ROADSTER"
            color: "#ffffff"
            font.pixelSize: 32
            font.weight: Font.Bold
        }

        Rectangle {
            width: 156
            height: 3
            radius: 2
            color: "#44ffffff"

            Rectangle {
                id: progressFill
                width: 0
                height: parent.height
                radius: parent.radius
                color: "#ffffff"
            }
        }
    }

    SequentialAnimation {
        running: true

        ParallelAnimation {
            NumberAnimation { target: splashImage; property: "opacity"; from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }
            NumberAnimation { target: splashImage; property: "scale"; from: 1.08; to: 1.02; duration: 900; easing.type: Easing.OutCubic }
            NumberAnimation { target: progressFill; property: "width"; from: 0; to: 156; duration: root.duration; easing.type: Easing.InOutCubic }
        }

        PauseAnimation { duration: Math.max(250, root.duration - 920) }

        NumberAnimation {
            target: root
            property: "opacity"
            from: 1
            to: 0
            duration: 420
            easing.type: Easing.InOutCubic
        }

        ScriptAction { script: root.finished() }
    }
}
