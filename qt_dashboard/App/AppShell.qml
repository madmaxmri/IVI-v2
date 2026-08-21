import QtQuick
import QtQuick.Layouts
import QtPositioning
import "../controls"
import "../Theme"

pragma ComponentBehavior: Bound

Item {
    id: root
    anchors.fill: parent

    signal lockRequested()

    property int currentScreen: 0
    property bool locked: false
    property var navigationState: navigationManager

    QtObject {
        id: sharedNavigationState

        property int routeMode: 0
        property bool navigationActive: false
        property bool routeResolving: false
        property bool trafficVisible: true
        property bool showPois: true
        property bool headingUp: false
        property bool mapDepthEnabled: true
        property real routeProgress: 0.0

        property string activeInputRole: "destination"
        property string startQuery: "Buckingham Palace, London"
        property string destinationQuery: "Firost State"
        property string startName: "Buckingham Palace"
        property string startAddress: "London SW1A"
        property string destinationName: "Firost State"
        property string destinationAddress: "Marynska 22, 00-765"
        property string routeStatusText: "Ready"
        property string pendingRouteAction: "preview"

        property var startCoordinate: QtPositioning.coordinate(51.5018, -0.1419)
        property var destinationCoordinate: QtPositioning.coordinate(51.5154, -0.1180)
    }

    Rectangle {
        anchors.fill: parent
        color: Styles.background

        Behavior on color { ColorAnimation { duration: 180 } }
    }

    Rectangle {
        id: sideRail
        width: 70
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        color: "#15161b"

        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: 22
            anchors.bottomMargin: 22
            spacing: 18

            Canvas {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.7
                    for (var i = 0; i < 4; ++i) {
                        var x = 8 + (i % 2) * 11
                        var y = 8 + Math.floor(i / 2) * 11
                        ctx.beginPath()
                        ctx.arc(x, y, 4.5, 0, Math.PI * 2)
                        ctx.stroke()
                    }
                }
            }

            Item { Layout.preferredHeight: 46 }

            HomeButton {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                setIcon: Styles.iconPath("Home Icon.svg")
                checked: root.currentScreen === 0
                onClicked: root.currentScreen = 0
            }
            HomeButton {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                setIcon: Styles.iconPath("Car Settings Icon.svg")
                checked: root.currentScreen === 1
                onClicked: root.currentScreen = 1
            }
            HomeButton {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                setIcon: "qrc:/assets/icons/Media Icon.svg"
                checked: root.currentScreen === 2
                onClicked: root.currentScreen = 2
            }
            HomeButton {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                setIcon: Styles.iconPath("Navigation Icon.svg")
                checked: root.currentScreen === 3
                onClicked: root.currentScreen = 3
            }
            HomeButton {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                setIcon: Styles.iconPath("Climate Control Icon.svg")
                checked: root.currentScreen === 4
                onClicked: root.currentScreen = 4
            }

            Item { Layout.fillHeight: true }

            HomeButton {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                setIcon: Styles.iconPath("lock.svg")
                checked: root.locked
                onClicked: root.lockRequested()
            }
        }
    }

    ColumnLayout {
        anchors.left: sideRail.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        spacing: 0

        TopCommandBar {
            Layout.fillWidth: true
            Layout.preferredHeight: 74
        }

        Loader {
            Layout.fillWidth: true
            Layout.fillHeight: true
            sourceComponent: {
                switch (root.currentScreen) {
                case 0: return homeScreen
                case 1: return myCarScreen
                case 2: return musicScreen
                case 3: return navigationScreen
                case 4: return workScreen
                default: return homeScreen
                }
            }
        }
    }

    Component { id: homeScreen; HomeScreen { anchors.fill: parent; navigationState: root.navigationState } }
    Component { id: myCarScreen; MyCarScreen { anchors.fill: parent; navigationState: root.navigationState } }
    Component { id: musicScreen; MusicScreen { anchors.fill: parent } }
    Component { id: navigationScreen; NavigationScreen { anchors.fill: parent; navigationState: root.navigationState } }
    Component { id: workScreen; WorkScreen { anchors.fill: parent } }

    component TopCommandBar: Item {
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            spacing: 22

            Rectangle {
                Layout.fillWidth: true
                Layout.minimumWidth: 220
                Layout.maximumWidth: 420
                Layout.preferredWidth: parent.width * 0.28
                Layout.preferredHeight: 38
                radius: 19
                color: Styles.panelAlt
                border.color: Styles.line
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 17
                    anchors.rightMargin: 17
                    spacing: 10
                    Image { source: Styles.iconPath("Volume Icon.svg"); Layout.preferredWidth: 15; Layout.preferredHeight: 15; opacity: 0.75 }
                    Text { text: "Give a voice command"; color: Styles.text; font.pixelSize: 12; font.weight: Font.DemiBold }
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                Layout.preferredWidth: 82
                Layout.preferredHeight: 38
                radius: 19
                color: Styles.panelAlt
                border.color: Styles.line
                border.width: 1
                Rectangle {
                    width: parent.width / 2 - 4
                    height: parent.height - 8
                    radius: 15
                    y: 4
                    x: Styles.dark ? parent.width / 2 : 4
                    color: Styles.panel
                    border.color: Styles.line
                    Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                }
                Row {
                    anchors.centerIn: parent
                    spacing: 8
                    Text { text: "Light"; color: Styles.dark ? Styles.textMuted : Styles.text; font.pixelSize: 11; font.weight: Font.Bold }
                    Text { text: "Dark"; color: Styles.dark ? Styles.text : Styles.textMuted; font.pixelSize: 11; font.weight: Font.Bold }
                }
                MouseArea { anchors.fill: parent; onClicked: Styles.dark = !Styles.dark }
            }

            HomeButton {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38
                setIcon: Styles.iconPath("Cloud Icon.svg")
                checked: false
            }

            Rectangle {
                Layout.preferredWidth: 130
                Layout.preferredHeight: 38
                radius: 19
                color: Styles.panel
                border.color: Styles.line
                border.width: 1
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 9
                    anchors.rightMargin: 12
                    spacing: 8
                    Rectangle { Layout.preferredWidth: 24; Layout.preferredHeight: 24; radius: 12; color: "#101116" }
                    Text { text: "Hello, Jake"; color: Styles.text; font.pixelSize: 11; font.weight: Font.Bold }
                    Item { Layout.fillWidth: true }
                    Text { text: "22 May"; color: Styles.textMuted; font.pixelSize: 10; font.weight: Font.Bold }
                }
            }
        }
    }

}
