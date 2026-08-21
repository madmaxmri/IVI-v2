import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import PlayerController 1.0
import "../controls"
import "../Theme"
Item {
    id: root
    implicitHeight: 92

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Styles.panel
        border.color: Styles.line
        border.width: 1
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        Rectangle {
            Layout.preferredWidth: 64
            Layout.preferredHeight: 64
            radius: 12
            color: Styles.panelAlt
            border.color: Styles.line
            border.width: 1
            clip: true

            Image {
                anchors.fill: parent
                anchors.margins: 2
                fillMode: Image.PreserveAspectCrop
                source: PlayerController.currentSong ? PlayerController.currentSong.imageSource : ""
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                text: PlayerController.currentSong ? PlayerController.currentSong.title : "No song"
                color: Styles.text
                font.pixelSize: 13
                font.weight: 700
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Text {
                text: PlayerController.currentSong ? PlayerController.currentSong.authorName : ""
                color: Styles.textMuted
                font.pixelSize: 11
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        RowLayout {
            spacing: 8
            HomeButton { Layout.preferredWidth: 38; Layout.preferredHeight: 38; checked: PlayerController.shuffle; setIcon:"qrc:/assets/icons/mingcute--shuffle-2-fill.svg"; onClicked: PlayerController.toggleShuffle() }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon:"qrc:/assets/icons/mage--previous-fill.svg"; onClicked: PlayerController.switchToPreviousSong() }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: PlayerController.playing ? "qrc:/assets/icons/mage--pause-fill.svg" : "qrc:/assets/icons/mage--play-fill.svg";  onClicked: PlayerController.playPause() }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: "qrc:/assets/icons/mage--next-fill.svg"; onClicked: PlayerController.switchToNextSong() }
            HomeButton { Layout.preferredWidth: 38; Layout.preferredHeight: 38; checked: PlayerController.repeatMode > 0; setIcon: PlayerController.repeatMode === 2 ? "qrc:/assets/icons/lucide--repeat-1.svg" : "qrc:/assets/icons/mi--repeat.svg"; onClicked: PlayerController.cycleRepeatMode() }
        }
    }
}

