import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects

import "../3D"
import "../controls"
import "../Theme"
import PlayerController 1.0
import AudioSearchModel 1.0

pragma ComponentBehavior: Bound

Item {
    id: root

    property color ink: Styles.text
    property color muted: Styles.textMuted
    property color line: Styles.line
    property color cardColor: Styles.panel
    property color altColor: Styles.panelAlt
    property bool emergencyOn: false
    property bool climateOn: true
    property real airLevel: 0.36
    property real humidityLevel: 0.70
    property int climateTemperature: 22
    property int musicLibraryPeriod: 0
    property var navigationState: null
    property bool rosOnlyMode: rosDashboardClient.enabled
    readonly property int musicLibraryPlayedCount: musicLibraryPeriod === 0
            ? PlayerController.todayPlayedCount
            : (musicLibraryPeriod === 1 ? PlayerController.weekPlayedCount : PlayerController.monthPlayedCount)

    function formatTime(ms) {
        if (!ms || ms <= 0)
            return "00:00"
        var totalSeconds = Math.floor(ms / 1000)
        var minutes = Math.floor(totalSeconds / 60)
        var seconds = totalSeconds % 60
        return (minutes < 10 ? "0" : "") + minutes + ":" + (seconds < 10 ? "0" : "") + seconds
    }

    function musicLibraryPeriodMatches(playedToday, playedThisWeek, playedThisMonth) {
        if (musicLibraryPeriod === 0)
            return playedToday
        if (musicLibraryPeriod === 1)
            return playedThisWeek
        return playedThisMonth
    }

    function musicLibraryPeriodText() {
        if (musicLibraryPeriod === 0)
            return "today"
        if (musicLibraryPeriod === 1)
            return "this week"
        return "this month"
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        anchors.bottomMargin: 24
        spacing: 18

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 360
            Layout.preferredWidth: root.width * 0.38
            spacing: 18

            Card {
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.preferredHeight: root.height * 0.40
                Layout.minimumHeight: 300
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Text {
                            text: "Location Live"
                            color: root.ink
                            font.pixelSize: 25
                            font.weight: Font.Bold
                        }
                        Item { Layout.fillWidth: true }
                        SmallCircle { iconSource: Styles.iconPath("Navigation Icon.svg") }
                        SmallCircle { iconSource: Styles.iconPath("Cloud Icon.svg"); opacity: 0.55 }
                        SmallCircle { iconSource: "qrc:/assets/icons/lock.svg"; selected: true }
                        SmallCircle { iconSource: "qrc:/assets/icons/Double Arrows.svg"; opacity: 0.55 }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        Rectangle {
                            anchors.fill: parent
                            radius: 18
                            color: Styles.panel
                            clip: true

                            MapPanel {
                                anchors.fill: parent
                                navigationState: root.navigationState
                            }
                        }
                    }
                }
            }

            Card {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: root.height * 0.58
                Layout.minimumHeight: 440

                RowLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 18
                    spacing: 18
                    Text { text: "Music library"; color: root.ink; font.pixelSize: 17; font.weight: Font.Bold }
                    LibraryPeriodButton { label: "Today"; selected: root.musicLibraryPeriod === 0; Layout.leftMargin: 8; onClicked: root.musicLibraryPeriod = 0 }
                    LibraryPeriodButton { label: "Week"; selected: root.musicLibraryPeriod === 1; onClicked: root.musicLibraryPeriod = 1 }
                    LibraryPeriodButton { label: "Monthly"; selected: root.musicLibraryPeriod === 2; onClicked: root.musicLibraryPeriod = 2 }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: PlayerController.currentSong ? PlayerController.currentSong.title : "No song"
                        color: "#6f7278"
                        font.pixelSize: 10
                        elide: Text.ElideRight
                        Layout.preferredWidth: 120
                    }
                }

                ColumnLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 18
                    anchors.topMargin: 56
                    spacing: 0

                    SongHeader { Layout.fillWidth: true; Layout.preferredHeight: 24 }
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 122
                        Layout.maximumHeight: 122
                        clip: true

                        ListView {
                            anchors.fill: parent
                            clip: true
                            spacing: 4
                            model: PlayerController
                            delegate: SongListItem {
                                required property int index
                                required property string audioTitle
                                required property string audioAuthorName
                                required property url audioSource
                                required property url audioImageSource
                                required property bool playedToday
                                required property bool playedThisWeek
                                required property bool playedThisMonth
                                width: ListView.view.width
                                shown: root.musicLibraryPeriodMatches(playedToday, playedThisWeek, playedThisMonth)
                                title: audioTitle
                                sub: audioAuthorName
                                cover: audioImageSource
                                selected: PlayerController.currentSong && audioSource === PlayerController.currentSong.audioSource
                                actionText: selected ? "Now" : "Play"
                                onPressed: {
                                    PlayerController.switchToAudioByIndex(index)
                                    if (!PlayerController.playing)
                                        PlayerController.playPause()
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: root.musicLibraryPlayedCount === 0
                            text: "No songs played " + root.musicLibraryPeriodText()
                            color: "#a4a7ad"
                            font.pixelSize: 10
                            font.weight: Font.Bold
                        }
                    }

                    Text {
                        text: "API music list"
                        color: "#6f7278"
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        Layout.topMargin: 10
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 34
                        spacing: 8
                        TextField {
                            id: homeSearch
                            Layout.fillWidth: true
                            placeholderText: "Search API songs"
                            color: Styles.text
                            placeholderTextColor: Styles.textMuted
                            font.pixelSize: 10
                            onAccepted: AudioSearchModel.searchSong(text)
                            background: Rectangle { radius: 14; color: Styles.panelAlt; border.color: Styles.line }
                            leftPadding: 12
                            rightPadding: 12
                        }
                        Button {
                            id: homeSearchButton
                            Layout.preferredWidth: 72
                            text: AudioSearchModel.isSearching ? "..." : "Search"
                            enabled: !AudioSearchModel.isSearching
                            onClicked: AudioSearchModel.searchSong(homeSearch.text)
                            background: Rectangle { radius: 14; color: Styles.button; border.color: Styles.button }
                            contentItem: Text { text: homeSearchButton.text; color: Styles.buttonText; font.pixelSize: 10; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        }
                    }

                    ListView {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 104
                        Layout.maximumHeight: 104
                        clip: true
                        spacing: 4
                        visible: true
                        model: AudioSearchModel
                        delegate: SongListItem {
                            required property string audioName
                            required property string audioAuthor
                            required property url audioSource
                            required property url audioImageSource
                            readonly property bool alreadyAdded: PlayerController.libraryRevision >= 0 && PlayerController.containsAudioSource(audioSource)
                            width: ListView.view.width
                            title: audioName
                            sub: audioAuthor
                            cover: audioImageSource
                            selected: alreadyAdded
                            actionText: alreadyAdded ? "Added" : "Add"
                            actionEnabled: !alreadyAdded
                            onPressed: {
                                if (!alreadyAdded)
                                    PlayerController.addAudio(audioName, audioAuthor, audioSource, audioImageSource)
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: false
            Layout.minimumWidth: 260
            Layout.preferredWidth: root.width * 0.26
            Layout.fillHeight: true
            spacing: 18

            Card {
                Layout.fillWidth: true
                Layout.preferredHeight: 64
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 17
                    anchors.rightMargin: 12
                    spacing: 12
                    SmallCircle { selected: true; iconSource: Styles.iconPath("Warningicon.svg") }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text { text: "Emergency"; color: root.ink; font.pixelSize: 12; font.weight: Font.Bold }
                        Text { text: "Use for Emergency case only"; color: "#9ea1a6"; font.pixelSize: 8 }
                    }
                    Text { text: root.emergencyOn ? "On" : "Off"; color: "#b8bac0"; font.pixelSize: 10; font.weight: Font.Bold }
                    ToggleSwitch { checked: root.emergencyOn; onToggled: function(checked) { root.emergencyOn = checked } }
                }
            }

            Card {
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.preferredHeight: 176
                Text { text: "Weather"; x: 17; y: 15; color: root.ink; font.pixelSize: 15; font.weight: Font.Bold }
                Text { text: "London, England"; x: 17; y: 38; color: "#a9acb0"; font.pixelSize: 9 }
                Text { text: "..."; anchors.right: parent.right; anchors.top: parent.top; anchors.rightMargin: 16; anchors.topMargin: 12; color: "#bfc1c5"; font.pixelSize: 17 }

                Row {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    anchors.bottomMargin: 17
                    spacing: 7
                    WeatherHour { hour: "11 AM"; iconSource: Styles.iconPath("Cloud Icon.svg"); temp: "14"; now: false }
                    WeatherHour { hour: "12 AM"; iconSource: Styles.iconPath("Cloud Icon.svg"); temp: "16"; now: false }
                    WeatherHour { hour: "Now"; iconSource: Styles.iconPath("Cloud Icon.svg"); temp: "14"; now: true }
                    WeatherHour { hour: "14 AM"; iconSource: Styles.iconPath("Cloud Icon.svg"); temp: "13"; now: false }
                    WeatherHour { hour: "15 AM"; iconSource: Styles.iconPath("Cloud Icon.svg"); temp: "12"; now: false }
                }
            }

            Card {
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.preferredHeight: 154
                Text { text: "Climate control"; x: 17; y: 15; color: root.ink; font.pixelSize: 15; font.weight: Font.Bold }
                Text { text: climateManager.powerOn ? "On" : "Off"; anchors.right: parent.right; anchors.top: parent.top; anchors.rightMargin: 45; anchors.topMargin: 20; color: "#b8bac0"; font.pixelSize: 10; font.weight: Font.Bold }
                ToggleSwitch { anchors.right: parent.right; anchors.top: parent.top; anchors.rightMargin: 12; anchors.topMargin: 15; checked: climateManager.powerOn; onToggled: function(checked) { climateManager.powerOn = checked } }

                Row {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: 17
                    anchors.rightMargin: 17
                    anchors.topMargin: 46
                    height: 30
                    spacing: 8

                    Repeater {
                        model: [18, 20, 22, 24]

                        delegate: TempButton {
                            required property int modelData

                            width: (parent.width - 24) / 4
                            height: 30
                            value: modelData
                            selected: Math.round(climateManager.driverTempC) === modelData
                            enabled: climateManager.powerOn
                            onClicked: {
                                climateManager.driverTempC = modelData
                                climateManager.passengerTempC = modelData
                            }
                        }
                    }
                }

                SliderLine {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: 28
                    anchors.rightMargin: 28
                    anchors.topMargin: 86
                    label: "Air"
                    value: Math.max(0, Math.min(1, (climateManager.driverTempC - 16) / 12))
                    number: Math.round(climateManager.driverTempC) + "C"
                    enabled: climateManager.powerOn
                    onValueEdited: {
                        var nextTemp = Math.round(16 + value * 12)
                        climateManager.driverTempC = nextTemp
                        climateManager.passengerTempC = nextTemp
                    }
                }
                SliderLine { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.leftMargin: 28; anchors.rightMargin: 28; anchors.topMargin: 122; label: "Humidity"; value: climateManager.humidityPercent / 100; number: Math.round(climateManager.humidityPercent) + "%"; enabled: climateManager.powerOn; onValueEdited: climateManager.humidityPercent = Math.round(value * 100) }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: root.height * 0.36
                Layout.minimumHeight: 250
                Card {
                    z: 2
                    width: Math.min(parent.width * 0.80, 260)
                    height: Math.min(parent.height * 0.50, 250)
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 8
                    radius: 20
                    color: "#aeb0b2"
                    Image {
                        anchors.fill: parent
                        anchors.margins: 2
                        source: PlayerController.currentSong ? PlayerController.currentSong.imageSource : "qrc:/assets/audioImage/overdrive.jpg"
                        fillMode: Image.PreserveAspectCrop
                        opacity: 0.72
                    }
                    SmallCircle {
                        anchors.centerIn: parent
                        width: 50
                        height: 50
                        selected: false
                        iconSource: PlayerController.playing ? "qrc:/assets/icons/mage--pause-fill.svg" : "qrc:/assets/icons/mage--play-fill.svg"
                    }
                    MouseArea { anchors.fill: parent; onClicked: PlayerController.playPause() }
                }

                Rectangle {
                    z: 1
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: Math.max(160, parent.height - 88)
                    radius: 26
                    color: "#111216"

                    Equalizer {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        anchors.topMargin: 83
                        height: 44
                    }

                    Text {
                        text: PlayerController.currentSong ? PlayerController.currentSong.title + " - " + PlayerController.currentSong.authorName : "No song selected"
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.leftMargin: 22
                        anchors.rightMargin: 22
                        anchors.topMargin: 138
                        color: "#ffffff"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }

                    Text { text: root.formatTime(PlayerController.position); x: 22; y: 170; color: "#ffffff"; font.pixelSize: 9 }
                    Text { text: root.formatTime(PlayerController.duration); anchors.right: parent.right; anchors.rightMargin: 22; y: 170; color: "#ffffff"; font.pixelSize: 9 }

                    Slider {
                        id: homeMusicProgress
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 22
                        anchors.rightMargin: 22
                        anchors.bottomMargin: 58
                        height: 24
                        from: 0
                        to: Math.max(1, PlayerController.duration)
                        value: PlayerController.position
                        onMoved: PlayerController.seek(value)
                        background: Rectangle {
                            x: homeMusicProgress.leftPadding
                            y: homeMusicProgress.topPadding + homeMusicProgress.availableHeight / 2 - height / 2
                            width: homeMusicProgress.availableWidth
                            height: 3
                            radius: 2
                            color: "#34363b"
                            Rectangle {
                                width: homeMusicProgress.visualPosition * parent.width
                                height: parent.height
                                radius: 2
                                color: "#ffffff"
                            }
                        }
                        handle: Rectangle {
                            x: homeMusicProgress.leftPadding + homeMusicProgress.visualPosition * (homeMusicProgress.availableWidth - width)
                            y: homeMusicProgress.topPadding + homeMusicProgress.availableHeight / 2 - height / 2
                            width: 12
                            height: 12
                            radius: 6
                            color: "#ffffff"
                        }
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 10
                        spacing: 8
                        HomeButton { width: 34; height: 34; checked: PlayerController.shuffle; setIcon: "qrc:/assets/icons/mingcute--shuffle-2-fill.svg"; onClicked: PlayerController.toggleShuffle() }
                        HomeButton { width: 38; height: 38; setIcon: "qrc:/assets/icons/mage--previous-fill.svg"; onClicked: PlayerController.switchToPreviousSong() }
                        HomeButton { width: 38; height: 38; setIcon: PlayerController.playing ? "qrc:/assets/icons/mage--pause-fill.svg" : "qrc:/assets/icons/mage--play-fill.svg"; onClicked: PlayerController.playPause() }
                        HomeButton { width: 38; height: 38; setIcon: "qrc:/assets/icons/mage--next-fill.svg"; onClicked: PlayerController.switchToNextSong() }
                        HomeButton { width: 34; height: 34; checked: PlayerController.repeatMode > 0; setIcon: PlayerController.repeatMode === 2 ? "qrc:/assets/icons/lucide--repeat-1.svg" : "qrc:/assets/icons/mi--repeat.svg"; onClicked: PlayerController.cycleRepeatMode() }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: 320
            Layout.preferredWidth: root.width * 0.34
            spacing: 16

            Card {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(360, root.height * 0.54)
                Layout.minimumHeight: 330

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Car model"; color: root.ink; font.pixelSize: 16; font.weight: Font.Bold }
                        Item { Layout.fillWidth: true }
                        Text { text: "..."; color: "#bfc1c5"; font.pixelSize: 17 }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Rectangle { Layout.preferredWidth: 18; Layout.preferredHeight: 18; radius: 9; border.color: Styles.line; color: Styles.panel }
                        Text { text: "Side profile"; color: Styles.textMuted; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 220
                        clip: true

                        CarScene {
                            id: homeCarScene
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 78
                            opacity: 0.96
                            autoRotate: false
                            yaw: 90
                            modelScale: 1.02
                            modelOffset: Qt.vector3d(0, -10, 0)
                            modelRotationOffset: Qt.vector3d(
                                6,
                                0,
                                0
                            )
                            floorYOffset: 0
                            floorSize: 64
                            backgroundColor: Styles.dark ? "#111821" : "#edf2f6"
                            floorColor: Styles.dark ? "#070b12" : "#374151"
                            keyLightColor: Styles.dark ? "#eef5ff" : "#f8fbff"
                            fillLightColor: Styles.dark ? "#72849a" : "#c2ceda"
                            rimLightColor: Styles.dark ? "#8fb9ff" : "#a8caff"
                            sceneBrightness: Styles.dark ? 34 : 30
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 112
                            gradient: Gradient {
                                GradientStop { position: 0; color: Qt.rgba(homeCarScene.backgroundColor.r, homeCarScene.backgroundColor.g, homeCarScene.backgroundColor.b, 0) }
                                GradientStop { position: 1; color: Styles.panel }
                            }
                        }

                        Text {
                            id: carName
                            text: "Tesla Roadster"
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 38
                            color: Styles.text
                            font.pixelSize: 24
                            font.weight: Font.Medium
                        }
                        Text {
                            text: "2020 Performance Prototype"
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: carName.bottom
                            anchors.topMargin: 6
                            color: Styles.text
                            font.pixelSize: 14
                        }
                    }

                    GearControl {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                    }
                }
            }

            ServiceTile {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: Math.max(220, root.height * 0.30)
                Layout.minimumHeight: 210
            }
        }
    }

    component Card: Rectangle {
        radius: 16
        color: root.cardColor
        border.color: root.line
        border.width: 1
        clip: true
    }

    component SmallCircle: Rectangle {
        property string iconSource: ""
        property bool selected: false
        width: 34
        height: 34
        radius: 17
        color: Styles.button
        opacity: selected ? 1.0 : 0.78
        border.color: selected ? Styles.buttonText : "#00000000"
        border.width: 1
        Image {
            id: smallCircleIcon
            anchors.centerIn: parent
            width: 16
            height: 16
            source: iconSource
            fillMode: Image.PreserveAspectFit
            opacity: selected ? 1 : 0.58
        }
        ColorOverlay {
            anchors.fill: smallCircleIcon
            source: smallCircleIcon
            color: Styles.buttonText
            opacity: selected ? 1 : 0.58
            visible: iconSource.length > 0
        }
    }

    component ToggleSwitch: Rectangle {
        id: toggle
        property bool checked: false
        signal toggled(bool checked)
        width: 30
        height: 17
        radius: 9
        color: Styles.button
        opacity: checked ? 1.0 : 0.72
        border.color: checked ? Styles.buttonText : "#00000000"
        border.width: 1
        Rectangle {
            width: 13
            height: 13
            radius: 7
            y: 2
            x: toggle.checked ? parent.width - width - 2 : 2
            color: Styles.buttonText
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                toggle.checked = !toggle.checked
                toggle.toggled(toggle.checked)
            }
        }
    }

    component RoutePill: Rectangle {
        property alias text: label.text
        property string iconSource: ""
        width: 58
        height: 25
        radius: 12
        color: Styles.panel
        border.color: Styles.line
        Row {
            anchors.centerIn: parent
            spacing: 4
            Image { source: iconSource; width: 11; height: 11; anchors.verticalCenter: parent.verticalCenter }
            Text { id: label; color: Styles.text; font.pixelSize: 9; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
        }
    }

    component MapSketch: Canvas {
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.fillStyle = "#e7e8e9"
            ctx.fillRect(0, 0, width, height)
            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 4
            var roads = [
                [[-20, 60], [width * 0.35, 20], [width + 20, 0]],
                [[-10, 160], [width * 0.45, 130], [width + 20, 95]],
                [[20, height - 60], [width * 0.48, height - 120], [width + 20, height - 145]],
                [[85, -20], [115, height + 20]],
                [[220, -20], [250, height + 20]],
                [[width - 90, -20], [width - 65, height + 20]]
            ]
            for (var r = 0; r < roads.length; r++) {
                ctx.beginPath()
                ctx.moveTo(roads[r][0][0], roads[r][0][1])
                for (var p = 1; p < roads[r].length; p++) ctx.lineTo(roads[r][p][0], roads[r][p][1])
                ctx.stroke()
            }

            ctx.fillStyle = "#d9dcdf"
            rounded(ctx, width * 0.45, height * 0.28, 82, 58, 14)
            ctx.fill()

            ctx.strokeStyle = "#1e2025"
            ctx.lineWidth = 3
            ctx.beginPath()
            ctx.moveTo(width * 0.35, height * 0.70)
            ctx.lineTo(width * 0.33, height * 0.51)
            ctx.lineTo(width * 0.62, height * 0.43)
            ctx.lineTo(width * 0.60, height * 0.19)
            ctx.stroke()

            ctx.fillStyle = "#15161b"
            ctx.beginPath()
            ctx.arc(width * 0.35, height * 0.70, 8, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.arc(width * 0.35, height * 0.70, 3, 0, Math.PI * 2)
            ctx.fill()
        }
        function rounded(ctx, x, y, w, h, r) {
            ctx.beginPath()
            ctx.moveTo(x + r, y)
            ctx.arcTo(x + w, y, x + w, y + h, r)
            ctx.arcTo(x + w, y + h, x, y + h, r)
            ctx.arcTo(x, y + h, x, y, r)
            ctx.arcTo(x, y, x + w, y, r)
            ctx.closePath()
        }
    }

    component SongHeader: RowLayout {
        Text { text: "#"; color: "#b7bac0"; font.pixelSize: 9; Layout.preferredWidth: 28 }
        Text { text: "Track/Artist"; color: "#b7bac0"; font.pixelSize: 9; Layout.fillWidth: true }
        Text { text: "Album"; color: "#b7bac0"; font.pixelSize: 9; Layout.preferredWidth: 110 }
        Text { text: "Time"; color: "#b7bac0"; font.pixelSize: 9; Layout.preferredWidth: 42 }
        Text { text: "Add"; color: "#b7bac0"; font.pixelSize: 9; Layout.preferredWidth: 30 }
    }

    component SongRow: RowLayout {
        property string cover: ""
        property string title: ""
        property string sub: ""
        property string album: ""
        property string time: ""
        property bool active: false
        spacing: 10
        Image { source: cover; Layout.preferredWidth: 31; Layout.preferredHeight: 31; fillMode: Image.PreserveAspectCrop }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Text { text: title; color: active ? "#15161b" : "#4d5056"; font.pixelSize: 10; font.weight: Font.Bold; elide: Text.ElideRight; Layout.fillWidth: true }
            Text { text: sub; color: "#b6b9be"; font.pixelSize: 8; elide: Text.ElideRight; Layout.fillWidth: true }
        }
        Text { text: album; color: "#c0c3c8"; font.pixelSize: 9; Layout.preferredWidth: 110 }
        Text { text: time; color: "#76797f"; font.pixelSize: 9; Layout.preferredWidth: 42 }
        Text { text: active ? "on" : "+"; color: active ? "#15161b" : "#c5c8cc"; font.pixelSize: 11; font.weight: Font.Bold; Layout.preferredWidth: 30; horizontalAlignment: Text.AlignHCenter }
    }

    component SongListItem: Rectangle {
        id: songItem
        property string cover: ""
        property string title: ""
        property string sub: ""
        property bool selected: false
        property bool shown: true
        property bool actionEnabled: true
        property string actionText: "Play"
        signal pressed()
        visible: shown
        height: shown ? 46 : 0
        radius: 14
        color: selected ? Styles.panelAlt : Styles.panel
        border.color: selected ? Styles.textMuted : Styles.line
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 9
            Image { source: songItem.cover; Layout.preferredWidth: 30; Layout.preferredHeight: 30; fillMode: Image.PreserveAspectCrop }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text { text: songItem.title; color: Styles.text; font.pixelSize: 10; font.weight: Font.Bold; elide: Text.ElideRight; Layout.fillWidth: true }
                Text { text: songItem.sub; color: Styles.textMuted; font.pixelSize: 8; elide: Text.ElideRight; Layout.fillWidth: true }
            }
            Text { text: songItem.actionText; color: Styles.text; font.pixelSize: 9; font.weight: Font.Bold; Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight }
        }
        MouseArea {
            anchors.fill: parent
            enabled: songItem.actionEnabled
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: songItem.pressed()
        }
    }

    component LibraryPeriodButton: Item {
        id: periodButton
        property string label: ""
        property bool selected: false
        signal clicked()
        implicitWidth: periodLabel.implicitWidth + 4
        implicitHeight: 18

        Text {
            id: periodLabel
            anchors.centerIn: parent
            text: periodButton.label
            color: periodButton.selected ? Styles.text : Styles.textMuted
            font.pixelSize: 10
            font.weight: periodButton.selected ? Font.Bold : Font.Medium
            font.underline: periodButton.selected
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: periodButton.clicked()
        }
    }

    component WeatherHour: Rectangle {
        property string hour: ""
        property string iconSource: ""
        property string temp: ""
        property bool now: false
        width: 40
        height: 84
        radius: 20
        color: now ? (Styles.dark ? "#ffffff" : "#17191f") : "transparent"
        Column {
            anchors.centerIn: parent
            spacing: 7
            Text { text: hour; color: now ? (Styles.dark ? "#17191f" : "#ffffff") : Styles.text; font.pixelSize: 8; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; width: parent.parent.width }
            Image { source: iconSource; width: 17; height: 17; anchors.horizontalCenter: parent.horizontalCenter; opacity: now ? 1 : 0.72 }
            Text { text: temp; color: now ? (Styles.dark ? "#17191f" : "#ffffff") : Styles.text; font.pixelSize: 12; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; width: parent.parent.width }
        }
    }

    component TempButton: Rectangle {
        id: tempButton

        property int value: 0
        property bool selected: false
        signal clicked()

        radius: 17
        color: selected ? (Styles.dark ? "#ffffff" : Styles.button) : Styles.panelAlt
        border.color: selected ? (Styles.dark ? "#ffffff" : Styles.button) : Styles.line
        border.width: 1
        opacity: enabled ? 1 : 0.42

        Text {
            anchors.centerIn: parent
            text: tempButton.value + "C"
            color: tempButton.selected ? (Styles.dark ? "#17191f" : Styles.buttonText) : Styles.text
            font.pixelSize: 11
            font.weight: Font.Bold
        }

        MouseArea {
            anchors.fill: parent
            enabled: tempButton.enabled
            cursorShape: Qt.PointingHandCursor
            onClicked: tempButton.clicked()
        }

        Behavior on color { ColorAnimation { duration: 140 } }
        Behavior on border.color { ColorAnimation { duration: 140 } }
    }

    component SliderLine: Item {
        id: sliderLine
        property string label: ""
        property real value: 0.5
        property string number: ""
        readonly property real trackLeft: 70
        readonly property real trackRight: 42
        readonly property real trackWidth: Math.max(1, width - trackLeft - trackRight)
        signal valueEdited(real value)
        height: 28
        opacity: enabled ? 1 : 0.45
        Text {
            text: sliderLine.label
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 58
            color: "#7d8085"
            font.pixelSize: 9
            font.weight: Font.Bold
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
        }
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; anchors.leftMargin: sliderLine.trackLeft; anchors.rightMargin: sliderLine.trackRight; height: 2; radius: 1; color: Styles.line }
        Rectangle { x: sliderLine.trackLeft + sliderLine.trackWidth * sliderLine.value - width / 2; anchors.verticalCenter: parent.verticalCenter; width: 52; height: 18; radius: 9; color: Styles.panelAlt; border.color: Styles.line }
        Text { text: sliderLine.number; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; width: 34; color: Styles.textMuted; font.pixelSize: 9; font.weight: Font.Bold; horizontalAlignment: Text.AlignRight }
        MouseArea {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: sliderLine.trackLeft
            anchors.rightMargin: sliderLine.trackRight
            height: 28
            enabled: sliderLine.enabled
            onPressed: function(mouse) { updateValue(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateValue(mouse.x) }
            function updateValue(localX) {
                var next = Math.max(0, Math.min(1, localX / width))
                sliderLine.valueEdited(next)
            }
        }
    }

    component Equalizer: Canvas {
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 2
            for (var x = 0; x < width; x += 8) {
                var h = 7 + Math.abs(Math.sin(x / 13)) * 31
                ctx.beginPath()
                ctx.moveTo(x, height / 2 - h / 2)
                ctx.lineTo(x, height / 2 + h / 2)
                ctx.stroke()
            }
        }
    }

    component GearControl: Rectangle {
        id: gearControl

        property var gears: ["R", "P", "N", "D", "S"]
        property string currentGear: clusterController.gear

        radius: height / 2
        color: Styles.panelAlt
        border.color: Styles.line
        border.width: 1
        clip: true

        RowLayout {
            anchors.fill: parent
            anchors.margins: 4
            spacing: 0

            Repeater {
                model: gearControl.gears

                delegate: Item {
                    id: gearButton

                    required property string modelData
                    readonly property bool selected: gearControl.currentGear === modelData

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width - 4, 58)
                        height: parent.height
                        radius: height / 2
                        color: gearButton.selected ? Styles.panel : "transparent"
                        border.color: gearButton.selected ? Styles.line : "transparent"
                        border.width: 1

                        Behavior on color { ColorAnimation { duration: 140 } }
                    }

                    Text {
                        text: gearButton.modelData
                        anchors.centerIn: parent
                        color: gearButton.selected ? Styles.text : Styles.textMuted
                        font.pixelSize: 14
                        font.weight: Font.Bold
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: clusterController.setGear(gearButton.modelData)
                    }
                }
            }
        }
    }

    component ServiceTile: Rectangle {
        id: serviceTile

        readonly property real batteryPercent: Math.max(0, Math.min(100, (clusterController.range / 420.0) * 100.0))

        radius: 16
        color: Styles.panel
        border.color: Styles.line
        border.width: 1
        clip: true

        RowLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 120
                spacing: 8

                Text {
                    text: "Station"
                    color: root.ink
                    font.pixelSize: 16
                    font.weight: Font.Medium
                }

                Text {
                    text: "See location ->"
                    color: Styles.textMuted
                    font.pixelSize: 9
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 118
                    clip: true

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 2
                        spacing: Math.max(8, parent.width * 0.08)

                        Repeater {
                            model: 2

                            delegate: Item {
                                id: stationPump

                                required property int index

                                width: 48
                                height: 112

                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    width: 36
                                    height: 82
                                    radius: 5
                                    color: Styles.dark ? "#20242c" : "#202228"
                                    border.color: Styles.dark ? "#3a404c" : "#111216"
                                    border.width: 1

                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 9
                                        width: 24
                                        height: 25
                                        radius: 3
                                        color: Styles.dark ? "#5f6874" : "#6d7178"
                                    }

                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 43
                                        width: 8
                                        height: 30
                                        radius: 4
                                        color: Styles.dark ? "#d5d9de" : "#c9ccd0"
                                    }
                                }

                                Rectangle {
                                    x: stationPump.index === 0 ? 34 : 6
                                    y: 58
                                    width: 14
                                    height: 34
                                    radius: 7
                                    color: Styles.dark ? "#343a44" : "#d8dbe0"
                                    border.color: Styles.line
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                color: Styles.line
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 142
                spacing: 8

                Text {
                    text: "Battery"
                    color: root.ink
                    font.pixelSize: 16
                    font.weight: Font.Medium
                }

                Text {
                    text: clusterController.charging ? "Charging now ->" : "Range and trip ->"
                    color: Styles.textMuted
                    font.pixelSize: 9
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 118
                    clip: true

                    RowLayout {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 2
                        height: 112
                        spacing: 12

                        Rectangle {
                            id: homeBatteryIcon

                            property real pulseOpacity: 1.0

                            Layout.preferredWidth: 50
                            Layout.preferredHeight: 98
                            Layout.alignment: Qt.AlignVCenter
                            radius: 12
                            color: Styles.dark ? "#f5f6f7" : "#181a1f"
                            opacity: clusterController.charging ? pulseOpacity : 0.92

                            Rectangle {
                                width: 20
                                height: 5
                                radius: 2
                                color: parent.color
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: -5
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.margins: 6
                                height: Math.max(8, (parent.height - 12) * serviceTile.batteryPercent / 100.0)
                                radius: 8
                                color: serviceTile.batteryPercent < 20
                                       ? "#ef4444"
                                       : (clusterController.charging ? "#1f8f68" : (Styles.dark ? "#94a3b8" : "#d9e2ec"))

                                Behavior on height {
                                    NumberAnimation {
                                        duration: 420
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                Behavior on color { ColorAnimation { duration: 180 } }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: Math.round(serviceTile.batteryPercent) + "%"
                                color: Styles.dark ? "#101216" : "#ffffff"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                            }

                            SequentialAnimation on pulseOpacity {
                                running: clusterController.charging
                                loops: Animation.Infinite
                                NumberAnimation { to: 0.78; duration: 520; easing.type: Easing.InOutQuad }
                                NumberAnimation { to: 1.0; duration: 520; easing.type: Easing.InOutQuad }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 14

                            Metric { value: Math.round(clusterController.range) + " km"; label: "Left" }
                            Metric { value: clusterController.charging ? "On" : "Off"; label: "Charging" }
                            Metric { value: clusterController.distanceTravelled + " km"; label: "Distance travelled" }
                        }
                    }
                }
            }
        }
    }

    component Metric: Column {
        property string value: ""
        property string label: ""
        spacing: 1
        Text { text: value; color: Styles.text; font.pixelSize: 12; font.weight: Font.Bold }
        Text { text: label; color: Styles.textMuted; font.pixelSize: 8 }
    }
}
