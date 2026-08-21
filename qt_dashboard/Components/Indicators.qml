import QtQuick
import Qt5Compat.GraphicalEffects
import QtMultimedia
import PlayerController 1.0

Item {
    id: root

    property bool leftSignal: clusterController.leftSignal
    property bool rightSignal: clusterController.rightSignal
    property bool hazard: clusterController.hazard
    property string mode: "eco"

    width: 200
    height: 40

    property color amber: "#00ff00"

    property int baseDelay: hazard ? 40 : 60
    property int cycleTime: hazard ? 320 : 480

    // ===== AUDIO =====
    MediaPlayer {
        id: indicatorPlayer
        source: "qrc:/sounds/indicator.mp3"

        audioOutput: AudioOutput {
            volume: PlayerController.systemVolume
        }

        onErrorOccurred: function(error, errorString) {
            console.log("Audio Error:", errorString)
        }
    }

    Timer {
        id: soundTimer
        interval: cycleTime
        running: leftSignal || rightSignal || hazard
        repeat: true

        onTriggered: {
            if (indicatorPlayer.playbackState !== MediaPlayer.PlayingState) {
                indicatorPlayer.play()
            } else {
                indicatorPlayer.stop()
                indicatorPlayer.play()
            }
        }
    }

    // ===== BACKGROUND =====
    Rectangle {
        anchors.fill: parent
        radius: 40
        color: mode === "sport" ? "#1a0000" : "#121212"
        border.color: "#444"
        border.width: 1
        opacity: 0.9
    }

    Row {
        anchors.centerIn: parent
        spacing: 40

        // ================= LEFT INDICATOR =================
        Row {
            id: leftRow
            spacing: 4
            property bool active: hazard || leftSignal

            Repeater {
                model: 5

                Rectangle {
                    width: 10
                    height: 6
                    radius: 3

                    property int indexPos: index

                    color: amber
                    opacity: 0.15

                    SequentialAnimation {
                        running: leftRow.active
                        loops: Animation.Infinite

                        PauseAnimation {
                            duration: indexPos * baseDelay
                        }

                        NumberAnimation {
                            target: parent
                            property: "opacity"
                            to: 1
                            duration: 120
                            easing.type: Easing.InOutQuad
                        }

                        NumberAnimation {
                            target: parent
                            property: "opacity"
                            to: 0.2
                            duration: cycleTime - (indexPos * baseDelay)
                        }
                    }

                    layer.enabled: true
                    layer.effect: DropShadow {
                        color: amber
                        radius: 10
                        samples: 16
                        opacity: parent.opacity
                    }
                }
            }
        }

        // ================= RIGHT INDICATOR =================
        Row {
            id: rightRow
            spacing: 4
            property bool active: hazard || rightSignal

            Repeater {
                model: 5

                Rectangle {
                    width: 10
                    height: 6
                    radius: 3

                    property int indexPos: index

                    color: amber
                    opacity: 0.15

                    SequentialAnimation {
                        running: rightRow.active
                        loops: Animation.Infinite

                        PauseAnimation {
                            duration: indexPos * baseDelay
                        }

                        NumberAnimation {
                            target: parent
                            property: "opacity"
                            to: 1
                            duration: 120
                            easing.type: Easing.InOutQuad
                        }

                        NumberAnimation {
                            target: parent
                            property: "opacity"
                            to: 0.2
                            duration: cycleTime - (indexPos * baseDelay)
                        }
                    }

                    layer.enabled: true
                    layer.effect: DropShadow {
                        color: amber
                        radius: 10
                        samples: 16
                        opacity: parent.opacity
                    }
                }
            }
        }
    }

    // ===== DEBUG (optional) =====
    Component.onCompleted: console.log("Indicators loaded")
    onLeftSignalChanged: console.log("Left:", leftSignal)
    onRightSignalChanged: console.log("Right:", rightSignal)
    onHazardChanged: console.log("Hazard:", hazard)
}
