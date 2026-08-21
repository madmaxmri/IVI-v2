import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import PlayerController 1.0
import AudioSearchModel 1.0
import "../Components"
import "../controls"
import "../Theme"

Item {
    id: root

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        anchors.bottomMargin: 24
        spacing: 18

        Rectangle {
            Layout.fillWidth: false
            Layout.minimumWidth: 420
            Layout.preferredWidth: root.width * 0.38
            Layout.fillHeight: true
            Layout.preferredHeight: root.height * 0.78
            Layout.minimumHeight: 520
            radius: 18
            color: Styles.panel
            border.color: Styles.line
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 18

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredHeight: root.height * 0.48
                    Layout.maximumHeight: root.height * 0.55
                    radius: 20
                    color: Styles.panelAlt
                    clip: true

                    Image {
                        anchors.fill: parent
                        anchors.margins: 6
                        source: PlayerController.currentSong ? PlayerController.currentSong.imageSource : ""
                        fillMode: Image.PreserveAspectCrop
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 5
                    Text {
                        text: PlayerController.currentSong ? PlayerController.currentSong.title : "No song selected"
                        color: Styles.text
                        font.pixelSize: 30
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Text {
                        text: PlayerController.currentSong ? PlayerController.currentSong.authorName : "Choose a track from the library"
                        color: Styles.textMuted
                        font.pixelSize: 16
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    HomeButton { Layout.preferredWidth: 30; Layout.preferredHeight: 30; checked: PlayerController.shuffle; setIcon: "qrc:/assets/icons/mingcute--shuffle-2-fill.svg"; onClicked: PlayerController.toggleShuffle() }
                    HomeButton { Layout.preferredWidth: 34; Layout.preferredHeight: 34; setIcon: "qrc:/assets/icons/mage--previous-fill.svg"; onClicked: PlayerController.switchToPreviousSong() }
                    HomeButton { Layout.preferredWidth: 44; Layout.preferredHeight: 44; setIcon: PlayerController.playing ? "qrc:/assets/icons/mage--pause-fill.svg" : "qrc:/assets/icons/mage--play-fill.svg"; onClicked: PlayerController.playPause() }
                    HomeButton { Layout.preferredWidth: 34; Layout.preferredHeight: 34; setIcon: "qrc:/assets/icons/mage--next-fill.svg"; onClicked: PlayerController.switchToNextSong() }
                    HomeButton { Layout.preferredWidth: 30; Layout.preferredHeight: 30; checked: PlayerController.repeatMode > 0; setIcon: PlayerController.repeatMode === 2 ? "qrc:/assets/icons/lucide--repeat-1.svg" : "qrc:/assets/icons/mi--repeat.svg"; onClicked: PlayerController.cycleRepeatMode() }
                    Item { Layout.fillWidth: true }
                    VolumeControl {
                        Layout.fillWidth: false
                        Layout.minimumWidth: 76
                        Layout.preferredWidth: 76
                        Layout.maximumWidth: 76
                        Layout.preferredHeight: 20
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                        iconSource: "qrc:/assets/icons/Volume Icon.svg"
                        value: PlayerController.musicVolume
                        foregroundColor: Styles.text
                        mutedColor: Styles.textMuted
                        trackColor: Styles.line
                        onChanged: function(next) { PlayerController.musicVolume = next }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 16

                    Slider {
                        id: musicProgress
                        anchors.centerIn: parent
                        width: Math.min(parent.width * 0.76, 380)
                        height: 16
                        from: 0
                        to: Math.max(1, PlayerController.duration)
                        value: PlayerController.position
                        onMoved: PlayerController.seek(value)
                        background: Rectangle {
                            x: musicProgress.leftPadding
                            y: musicProgress.topPadding + musicProgress.availableHeight / 2 - height / 2
                            width: musicProgress.availableWidth
                            height: 2
                            radius: 1
                            color: Styles.line
                            Rectangle {
                                width: musicProgress.visualPosition * parent.width
                                height: parent.height
                                radius: 1
                                color: Styles.text
                            }
                        }
                        handle: Rectangle {
                            x: musicProgress.leftPadding + musicProgress.visualPosition * (musicProgress.availableWidth - width)
                            y: musicProgress.topPadding + musicProgress.availableHeight / 2 - height / 2
                            width: 8
                            height: 8
                            radius: 4
                            color: Styles.text
                        }
                    }
                }

            }
        }

        Rectangle {
            Layout.fillWidth: false
            Layout.fillHeight: true
            Layout.preferredWidth: root.width * 0.52
            Layout.minimumWidth: 480
            Layout.maximumWidth: 760
            Layout.preferredHeight: root.height * 0.78
            Layout.minimumHeight: 520
            radius: 18
            color: Styles.panel
            border.color: Styles.line

            Flickable {
                id: musicPaneFlick
                readonly property real listHeight: Math.max(260, (height - 132) / 2)
                anchors.fill: parent
                anchors.margins: 22
                clip: true
                contentWidth: width
                contentHeight: contentColumn.implicitHeight

                ColumnLayout {
                    id: contentColumn
                    width: musicPaneFlick.width
                    spacing: 14

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 14
                        Text { text: "Song library"; color: Styles.text; font.pixelSize: 22; font.weight: Font.Bold }
                        Item { Layout.fillWidth: true }
                        TextField {
                            id: searchField
                            Layout.fillWidth: true
                            Layout.minimumWidth: 180
                            Layout.preferredWidth: parent.width * 0.34
                            Layout.preferredHeight: 38
                            placeholderText: "Search Jamendo API"
                            color: Styles.text
                            placeholderTextColor: Styles.textMuted
                            onAccepted: AudioSearchModel.searchSong(text)
                            leftPadding: 14
                            rightPadding: 14
                            background: Rectangle { radius: 19; color: Styles.panelAlt; border.color: Styles.line }
                        }
                        Button {
                            id: importButton
                            Layout.preferredWidth: 86
                            Layout.preferredHeight: 38
                            text: AudioSearchModel.isSearching ? "..." : "Import"
                            enabled: !AudioSearchModel.isSearching
                            onClicked: AudioSearchModel.searchSong(searchField.text)
                            background: Rectangle { radius: 19; color: Styles.button; border.color: Styles.button }
                            contentItem: Text { text: importButton.text; color: Styles.buttonText; font.pixelSize: 12; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        }
                    }

                    Text {
                        text: "Library"
                        color: Styles.text
                        font.pixelSize: 13
                        font.weight: Font.Bold
                    }

                    ListView {
                        Layout.fillWidth: true
                        Layout.preferredHeight: musicPaneFlick.listHeight
                        Layout.minimumHeight: 260
                        clip: true
                        spacing: 4
                        model: PlayerController
                        delegate: TrackRow {
                            required property int index
                            required property string audioTitle
                            required property string audioAuthorName
                            required property url audioSource
                            required property url audioImageSource
                            width: ListView.view.width
                            imageSource: audioImageSource
                            title: audioTitle
                            author: audioAuthorName
                            active: PlayerController.currentSong && audioSource === PlayerController.currentSong.audioSource
                            actionLabel: active ? "Playing" : "Play"
                            onAction: {
                                PlayerController.switchToAudioByIndex(index)
                                if (!PlayerController.playing)
                                    PlayerController.playPause()
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text {
                            text: "API music list"
                            color: Styles.text
                            font.pixelSize: 13
                            font.weight: Font.Bold
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: AudioSearchModel.isSearching ? "Searching..." : "Search and add tracks"
                            color: Styles.textMuted
                            font.pixelSize: 11
                        }
                    }

                    ListView {
                        Layout.fillWidth: true
                        Layout.preferredHeight: musicPaneFlick.listHeight
                        Layout.minimumHeight: 260
                        clip: true
                        spacing: 4
                        model: AudioSearchModel
                        delegate: TrackRow {
                            required property string audioName
                            required property string audioAuthor
                            required property url audioSource
                            required property url audioImageSource
                            readonly property bool alreadyAdded: PlayerController.libraryRevision >= 0 && PlayerController.containsAudioSource(audioSource)
                            width: ListView.view.width
                            imageSource: audioImageSource
                            title: audioName
                            author: audioAuthor
                            active: alreadyAdded
                            actionLabel: alreadyAdded ? "Added" : "Add"
                            actionEnabled: !alreadyAdded
                            onAction: {
                                if (!alreadyAdded)
                                    PlayerController.addAudio(audioName, audioAuthor, audioSource, audioImageSource)
                            }
                        }
                    }
                }
            }
        }
    }

    component TrackRow: Rectangle {
        id: track
        property string imageSource: ""
        property string title: ""
        property string author: ""
        property bool active: false
        property bool actionEnabled: true
        property string actionLabel: "Play"
        signal action()

        height: 44
        radius: 13
        color: active ? Styles.panelAlt : Styles.panel
        border.color: active ? Styles.textMuted : Styles.line

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 10

            Image {
                source: track.imageSource
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                fillMode: Image.PreserveAspectCrop
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text { text: track.title; color: Styles.text; font.pixelSize: 13; font.weight: Font.Bold; elide: Text.ElideRight; Layout.fillWidth: true }
                Text { text: track.author; color: Styles.textMuted; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true }
            }

            Button {
                id: rowActionButton
                Layout.preferredWidth: 68
                Layout.preferredHeight: 24
                text: track.actionLabel
                enabled: track.actionEnabled
                opacity: track.actionEnabled ? 1.0 : 0.72
                onClicked: track.action()
                background: Rectangle { radius: 17; color: Styles.button; border.color: track.active ? Styles.buttonText : Styles.button }
                contentItem: Text { text: rowActionButton.text; color: Styles.buttonText; font.pixelSize: 10; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
        }
    }

}
