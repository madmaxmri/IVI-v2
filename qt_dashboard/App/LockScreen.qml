import QtQuick
import QtQuick.Layouts

Item {
    id: root

    signal unlocked()

    property date now: new Date()
    property int imageIndex: 0
    readonly property var imageSources: [
        "qrc:/assets/lock/OIY.jpg",
        "qrc:/assets/lock/TRE.jpg",
        "qrc:/assets/lock/VTR.jpg",
        "qrc:/assets/lock/YI.jpg"
    ]
    property string activeSource: imageSources[0]
    property string pendingSource: imageSources[1]
    property real dragOffset: 0
    property real dragStartY: 0
    readonly property real unlockThreshold: Math.max(110, height * 0.18)
    readonly property real unlockProgress: Math.min(1, Math.max(0, -dragOffset / unlockThreshold))

    function advanceImage() {
        imageIndex = (imageIndex + 1) % imageSources.length
        pendingSource = imageSources[imageIndex]
        incoming.opacity = 0
        incoming.scale = 1.10
        crossFade.restart()
    }

    function releaseUnlockDrag() {
        if (root.unlockProgress >= 1) {
            unlockSlide.restart()
            return
        }

        dragBack.restart()
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    Image {
        id: backgroundImage
        anchors.fill: parent
        source: root.activeSource
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        opacity: 1
        scale: 1.04
        transform: Translate { y: root.dragOffset }
    }

    Image {
        id: incoming
        anchors.fill: parent
        source: root.pendingSource
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        opacity: 0
        scale: 1.10
        transform: Translate { y: root.dragOffset }
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.38 - root.unlockProgress * 0.18
        transform: Translate { y: root.dragOffset }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Math.max(260, parent.height * 0.34)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#00000000" }
            GradientStop { position: 1.0; color: "#cc000000" }
        }
        transform: Translate { y: root.dragOffset }
    }

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 52
        anchors.rightMargin: 52
        anchors.bottomMargin: 44 - root.dragOffset
        spacing: 18
        opacity: 1 - root.unlockProgress * 0.28

        RowLayout {
            Layout.fillWidth: true
            spacing: 18

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: Qt.formatTime(root.now, "h:mm AP")
                    color: "#ffffff"
                    font.pixelSize: 58
                    font.weight: Font.Bold
                }

                Text {
                    text: Qt.formatDate(root.now, "dddd, MMMM d")
                    color: "#dfe2e5"
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }
            }

            Rectangle {
                Layout.preferredWidth: 154
                Layout.preferredHeight: 48
                radius: 24
                color: "#f6f7f9"
                border.color: "#55ffffff"
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 9

                    Image {
                        source: "qrc:/assets/icons/lock.svg"
                        width: 16
                        height: 16
                        anchors.verticalCenter: parent.verticalCenter
                        fillMode: Image.PreserveAspectFit
                    }

                    Text {
                        text: "Slide up"
                        color: "#111318"
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#33ffffff"
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18
        text: "Swipe up to unlock"
        color: "#ddffffff"
        font.pixelSize: 12
        font.weight: Font.DemiBold
        opacity: 0.68 - root.unlockProgress * 0.38
    }

    MouseArea {
        id: unlockGesture
        z: 20
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onPressed: function(mouse) {
            dragBack.stop()
            unlockSlide.stop()
            root.dragStartY = mouse.y - root.dragOffset
        }

        onPositionChanged: function(mouse) {
            if (!unlockGesture.pressed)
                return

            var nextOffset = mouse.y - root.dragStartY
            root.dragOffset = Math.max(-root.height, Math.min(0, nextOffset))
        }

        onReleased: root.releaseUnlockDrag()
        onCanceled: root.releaseUnlockDrag()
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.visible
        onTriggered: root.now = new Date()
    }

    Timer {
        interval: 2800
        repeat: true
        running: root.visible
        onTriggered: root.advanceImage()
    }

    SequentialAnimation {
        id: crossFade

        ParallelAnimation {
            NumberAnimation { target: incoming; property: "opacity"; from: 0; to: 1; duration: 620; easing.type: Easing.InOutCubic }
            NumberAnimation { target: incoming; property: "scale"; from: 1.10; to: 1.04; duration: 1500; easing.type: Easing.OutCubic }
            NumberAnimation { target: backgroundImage; property: "opacity"; from: 1; to: 0; duration: 620; easing.type: Easing.InOutCubic }
        }

        ScriptAction {
            script: {
                root.activeSource = root.pendingSource
                backgroundImage.opacity = 1
                backgroundImage.scale = 1.04
                incoming.opacity = 0
            }
        }
    }

    SequentialAnimation {
        running: root.visible
        loops: Animation.Infinite

        NumberAnimation { target: backgroundImage; property: "scale"; from: 1.04; to: 1.10; duration: 6200; easing.type: Easing.InOutSine }
        NumberAnimation { target: backgroundImage; property: "scale"; from: 1.10; to: 1.04; duration: 6200; easing.type: Easing.InOutSine }
    }

    NumberAnimation {
        id: dragBack
        target: root
        property: "dragOffset"
        to: 0
        duration: 220
        easing.type: Easing.OutCubic
    }

    SequentialAnimation {
        id: unlockSlide

        NumberAnimation {
            target: root
            property: "dragOffset"
            to: -root.height
            duration: 260
            easing.type: Easing.InCubic
        }

        ScriptAction {
            script: {
                root.dragOffset = 0
                root.unlocked()
            }
        }
    }
}
