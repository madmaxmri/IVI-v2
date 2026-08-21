pragma Singleton
import QtQuick

// Registered from C++ as module "Style" (see main.cpp).
QtObject {
    property color background: "#000000"
    property color accent: "#00ffcc"
    property color surface: "#101012"
    property color border: "#1c1c1e"
    property color text: "#e8e8ea"
    property color textMuted: "#aeb0b4"

    function alphaColor(hexColor, alpha) {
        var colorValue = Qt.color(hexColor)
        return Qt.rgba(colorValue.r, colorValue.g, colorValue.b, alpha)
    }
}

