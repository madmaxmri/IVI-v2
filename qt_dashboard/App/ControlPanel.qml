import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../Components"
import "../controls"
import "../assets"
import "../Theme"
import PlayerController 1.0
import AudioSearchModel 1.0

Item {
    id: root

    property bool wifiOn: true
    property bool bluetoothOn: true
    property bool sentryOn: false
    property bool locked: true
    property bool climateOn: true

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        // Top "info" row like the reference
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 84
            spacing: 12

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16
                color: Styles.panel
                border.color: Styles.line
                border.width: 1

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "How can I"; color: Styles.textMuted; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; width: parent.width }
                    Text { text: "I help?"; color: Styles.text; font.pixelSize: 14; font.weight: 800; horizontalAlignment: Text.AlignHCenter; width: parent.width }
                }
            }

            Rectangle {
                Layout.preferredWidth: 150
                Layout.fillHeight: true
                radius: 16
                color: Styles.panel
                border.color: Styles.line
                border.width: 1

                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Text { text: "Louis'"; color: Styles.textMuted; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; width: parent.width }
                    Text { text: "iPhone"; color: Styles.text; font.pixelSize: 13; font.weight: 800; horizontalAlignment: Text.AlignHCenter; width: parent.width }
                }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 3
            rowSpacing: 12
            columnSpacing: 12

            // Match the icon-only grid vibe from the reference
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: Styles.iconPath("Navigation Icon.svg"); checkable: false }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: "qrc:/assets/icons/Media Icon.svg";checkable: false }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: Styles.iconPath("lock.svg"); checked: locked; onClicked: locked = checked }

            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: "qrc:/assets/icons/Fan Icon.svg";checked: climateOn; onClicked: climateOn = checked }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: Styles.iconPath("Cloud Icon.svg"); checkable: false }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: "qrc:/assets/icons/Bluetooth Icon.svg"; checkable: false }

            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; checked: PlayerController.shuffle; setIcon:"qrc:/assets/icons/mingcute--shuffle-2-fill.svg"; onClicked: PlayerController.toggleShuffle() }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon:"qrc:/assets/icons/mage--previous-fill.svg"; onClicked: PlayerController.switchToPreviousSong() }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: PlayerController.playing ? "qrc:/assets/icons/mage--pause-fill.svg" : "qrc:/assets/icons/mage--play-fill.svg";  onClicked: PlayerController.playPause() }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; setIcon: "qrc:/assets/icons/mage--next-fill.svg"; onClicked: PlayerController.switchToNextSong() }
            HomeButton { Layout.fillWidth: true; Layout.fillHeight: true; checked: PlayerController.repeatMode > 0; setIcon: PlayerController.repeatMode === 2 ? "qrc:/assets/icons/lucide--repeat-1.svg" : "qrc:/assets/icons/mi--repeat.svg"; onClicked: PlayerController.cycleRepeatMode() }
        }

        MediaBar {
            Layout.fillWidth: true
            Layout.preferredHeight: 92
        }
    }
}

