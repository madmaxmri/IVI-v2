import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../assets"
import "../controls"
import "../Theme"
import PlayerController 1.0
import AudioSearchModel 1.0

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 64
                Layout.preferredHeight: 64
                radius: 14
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
                    font.pixelSize: 14
                    font.weight: 700
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: PlayerController.currentSong ? PlayerController.currentSong.authorName : ""
                    color: Styles.textMuted
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            HomeButton {
                Layout.fillWidth: true
                Layout.fillHeight: true
                checked: PlayerController.shuffle
                setIcon: "qrc:/assets/icons/mingcute--shuffle-2-fill.svg"
                onClicked: PlayerController.toggleShuffle()
            }
            HomeButton {
                Layout.fillWidth: true
                Layout.fillHeight: true
                setIcon: "qrc:/assets/icons/mage--previous-fill.svg"
                onClicked: PlayerController.switchToPreviousSong()
            }
            HomeButton {
                Layout.fillWidth: true
                Layout.fillHeight: true
                setIcon: PlayerController.playing ? "qrc:/assets/icons/mage--pause-fill.svg":"qrc:/assets/icons/mage--play-fill.svg"
                onClicked: PlayerController.playPause()
            }
            HomeButton {
                Layout.fillWidth: true
                Layout.fillHeight: true
                setIcon: "qrc:/assets/icons/mage--next-fill.svg"
                onClicked: PlayerController.switchToNextSong()
            }
            HomeButton {
                Layout.fillWidth: true
                Layout.fillHeight: true
                checked: PlayerController.repeatMode > 0
                setIcon: PlayerController.repeatMode === 2 ? "qrc:/assets/icons/lucide--repeat-1.svg" : "qrc:/assets/icons/mi--repeat.svg"
                onClicked: PlayerController.cycleRepeatMode()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Styles.line
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            TextField {
                id: search
                Layout.fillWidth: true
                placeholderText: "Search (Jamendo)…"
                onAccepted: AudioSearchModel.searchSong(text)
            }
            Button {
                id: goButton
                text: "Go"
                enabled: !AudioSearchModel.isSearching
                onClicked: AudioSearchModel.searchSong(search.text)
                background: Rectangle { radius: 14; color: Styles.button; border.color: Styles.button }
                contentItem: Text { text: goButton.text; color: Styles.buttonText; font.pixelSize: 12; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: AudioSearchModel.isSearching
            text: "Searching…"
            color: Styles.textMuted
            font.pixelSize: 12
        }

        TabBar {
            id: listTabs
            Layout.fillWidth: true
            TabButton {
                id: libraryTabButton
                text: "Library"
                background: Rectangle { radius: 12; color: Styles.button; opacity: listTabs.currentIndex === 0 ? 1.0 : 0.72; border.color: listTabs.currentIndex === 0 ? Styles.buttonText : "#00000000" }
                contentItem: Text { text: libraryTabButton.text; color: Styles.buttonText; font.pixelSize: 12; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
            TabButton {
                id: resultsTabButton
                text: "Results"
                background: Rectangle { radius: 12; color: Styles.button; opacity: listTabs.currentIndex === 1 ? 1.0 : 0.72; border.color: listTabs.currentIndex === 1 ? Styles.buttonText : "#00000000" }
                contentItem: Text { text: resultsTabButton.text; color: Styles.buttonText; font.pixelSize: 12; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: listTabs.currentIndex

            ListView {
                clip: true
                model: PlayerController
                delegate: Rectangle {
                    width: ListView.view.width
                    height: 54
                    radius: 12
                    color: (PlayerController.currentSong && audioSource
                            === PlayerController.currentSong.audioSource) ? Styles.panelAlt : Styles.panel
                    border.color: Styles.line
                    border.width: 1

                    Row {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Image {
                            width: 34
                            height: 34
                            fillMode: Image.PreserveAspectCrop
                            source: audioImageSource
                        }
                        Column {
                            width: parent.width - 120
                            spacing: 2
                            Text {
                                text: audioTitle
                                color: Styles.text
                                font.pixelSize: 12
                                font.weight: 600
                                elide: Text.ElideRight
                                width: parent.width
                            }
                            Text {
                                text: audioAuthorName
                                color: Styles.textMuted
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                width: parent.width
                            }
                        }

                        Item {
                            width: 1
                            height: 1
                        }

                        Button {
                            id: libraryPlayButton
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Play"
                            onClicked: PlayerController.switchToAudioByIndex(
                                           index)
                            background: Rectangle { radius: 14; color: Styles.button; border.color: Styles.button }
                            contentItem: Text { text: libraryPlayButton.text; color: Styles.buttonText; font.pixelSize: 12; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        }
                    }
                }
            }

            ListView {
                clip: true
                model: AudioSearchModel
                delegate: Rectangle {
                    width: ListView.view.width
                    height: 54
                    radius: 12
                    color: Styles.panel
                    border.color: Styles.line
                    border.width: 1

                    Row {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Image {
                            width: 34
                            height: 34
                            fillMode: Image.PreserveAspectCrop
                            source: audioImageSource
                        }
                        Column {
                            width: parent.width - 120
                            spacing: 2
                            Text {
                                text: audioName
                                color: Styles.text
                                font.pixelSize: 12
                                font.weight: 600
                                elide: Text.ElideRight
                                width: parent.width
                            }
                            Text {
                                text: audioAuthor
                                color: Styles.textMuted
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                width: parent.width
                            }
                        }

                        Button {
                            id: resultAddButton
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Add"
                            onClicked: PlayerController.addAudio(
                                           audioName, audioAuthor, audioSource,
                                           audioImageSource)
                            background: Rectangle { radius: 14; color: Styles.button; border.color: Styles.button }
                            contentItem: Text { text: resultAddButton.text; color: Styles.buttonText; font.pixelSize: 12; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        }
                    }
                }
            }
        }
    }
}
