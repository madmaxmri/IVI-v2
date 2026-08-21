import QtQuick

Item {
    id: root

    property var navigationState: null

    MapTile {
        anchors.fill: parent
        navigationState: root.navigationState
    }
}
