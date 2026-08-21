pragma Singleton
import QtQuick

QtObject {
    property bool dark: false
    property color background: dark ? "#101216" : "#f7f7f5"
    property color panel: dark ? "#050609" : "#ffffff"
    property color panelAlt: dark ? "#1c2028" : "#f4f5f6"
    property color line: dark ? "#3a404c" : "#eceef0"
    property color text: dark ? "#f5f6f7" : "#17191f"
    property color textMuted: dark ? "#a9adb4" : "#8f9399"
    property color accent: dark ? "#ffffff" : "#17191f"
    property color button: accent
    property color buttonText: dark ? "#17191f" : "#ffffff"
    property color buttonMutedText: dark ? "#5f646d" : "#d5d9de"
    property int cardRadius: 18
    property int controlRadius: 16
    property int pageMargin: 24
    property var lightThemeIcons: [
        "Car Settings Icon.svg",
        "Climate Control Icon.svg",
        "Cloud Icon.svg",
        "Home Icon.svg",
        "Home-icon-Add.svg",
        "lock.svg",
        "Navigation Icon.svg",
        "Plus-icon-add.svg",
        "Power Icon.svg",
        "Volume Icon.svg",
        "Warning.svg",
        "Warningicon.svg",
        "Wifi-icon.svg",
        "Work-icon-add.svg"
    ]

    function iconPath(fileName) {
        var folder = !dark && lightThemeIcons.indexOf(fileName) !== -1
                ? "lightTheme/"
                : ""
        return "qrc:/assets/icons/" + folder + fileName
    }
}
