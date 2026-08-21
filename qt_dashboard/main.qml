import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick3D
import QtQuick3D.Helpers
import "./assets"
import "./3D"
import "./App"

Window {
    id: root
    width: 1200
    height: 800
    visible: true
    color: "black"

    RootWindow {
        anchors.fill: parent
    }
}
