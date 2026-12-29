pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property string notificationBackend: Quickshell.env("QS_NOTIFICATION_BACKEND") ?? "quickshell"
    readonly property bool notificationsEnabled: notificationBackend === "quickshell"

    // Independent fallback palette for source previews. The Nix target maps
    // these literals to the current Guernica Base16 palette.
    readonly property color bgColor: "#141818"
    readonly property color bgLight: "#1e2424"
    readonly property color bgLightTranslucent: Qt.alpha(bgLight, 0.68)
    readonly property color bgLighter: "#3c4848"
    readonly property color fgColor: "#f8f8f8"
    readonly property color mutedColor: "#909090"
    readonly property color fgDim: Qt.tint(mutedColor, Qt.alpha(fgColor, 0.40))
    readonly property color accentColor: "#40c4ff"
    readonly property color warningColor: "#ffb000"
    readonly property color successColor: "#a0ff20"
    readonly property color errorColor: "#ff0060"
    readonly property color purpleColor: "#c080ff"
    readonly property color blueColor: "#6080ff"
    readonly property color yellowColor: "#ffe080"

    readonly property color activeColor: fgColor
    readonly property color inactiveColor: fgDim
    readonly property color warmAccent: activeColor

    readonly property color borderSubtle: Qt.rgba(1, 1, 1, 0.06)
    readonly property color borderNormal: Qt.rgba(1, 1, 1, 0.10)
    readonly property color borderHover: Qt.rgba(1, 1, 1, 0.14)
    readonly property color hoverBg: Qt.rgba(1, 1, 1, 0.1)
    readonly property color track: Qt.alpha(fgColor, 0.22)
    readonly property color focusRing: Qt.alpha(fgColor, 0.55)
    readonly property color hairline: Qt.alpha(fgColor, 0.12)
    readonly property color edge: Qt.alpha(fgColor, 0.08)
    readonly property color surface: Qt.alpha(bgColor, 0.80)
    readonly property color surfaceOpen: Qt.alpha(bgColor, 0.82)

    readonly property int rounding: 10
    readonly property int popupRadius: 15

    readonly property int islandMargin: 8
    readonly property int islandDockHeight: 50
    readonly property int islandDockRadius: 14
    readonly property int islandDockPadding: 16

    readonly property bool reducedMotion: Quickshell.env("QS_REDUCED_MOTION") === "1"
    readonly property int animFast: reducedMotion ? 0 : 100
    readonly property int animShort: reducedMotion ? 0 : 150
    readonly property int animMedium: reducedMotion ? 0 : 250
    readonly property int animGlide: reducedMotion ? 0 : 190
    readonly property int animMorph: reducedMotion ? 0 : 230

    readonly property int spacingXs: 4
    readonly property int spacingSm: 8
    readonly property int spacingMd: 12
    readonly property int spacingLg: 16
    readonly property int spacingXl: 20
    readonly property int spacingXxl: 24

    readonly property int fontXs: 11
    readonly property int fontSm: 13
    readonly property int fontBase: 15
    readonly property int fontLg: 17
    readonly property int fontXl: 20
    readonly property int fontXxl: 34

    readonly property int iconSm: 16
    readonly property int iconMd: 20
    readonly property int iconLg: 23

    readonly property color notificationSurface: bgLightTranslucent
    readonly property color notificationBorder: borderNormal
    readonly property int notificationRadius: rounding
    readonly property int notificationPadding: spacingLg
    readonly property int notificationGap: spacingSm
    readonly property int notificationIconSize: 36
}
