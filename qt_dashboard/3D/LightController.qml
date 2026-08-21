import QtQuick
import QtQuick3D

Node {
    id: root
    property real brightness: 8
    property color keyColor: "#ffffff"
    property color fillColor: "#dfe6ee"
    property color rimColor: "#b8d7ff"

    DirectionalLight {
        eulerRotation.x: -42
        eulerRotation.y: 28
        brightness: root.brightness * 0.62
        color: root.keyColor
        castsShadow: true
    }

    DirectionalLight {
        eulerRotation.x: -18
        eulerRotation.y: -132
        brightness: root.brightness * 0.10
        color: root.fillColor
    }

    DirectionalLight {
        eulerRotation.x: -12
        eulerRotation.y: 158
        brightness: root.brightness * 0.30
        color: root.rimColor
    }

    PointLight {
        x: -170
        y: 92
        z: 245
        brightness: root.brightness * 0.10
        color: "#ffffff"
    }

    PointLight {
        x: 135
        y: 245
        z: -155
        brightness: root.brightness * 0.08
        color: "#d9e8ff"
    }
}
