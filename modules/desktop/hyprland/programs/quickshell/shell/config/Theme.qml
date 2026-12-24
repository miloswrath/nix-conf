pragma Singleton

import QtQuick
import Quickshell

// Catppuccin Mocha with the mauve accent. All sizes and timings live here.
Singleton {
    readonly property color crust: "#11111b"
    readonly property color mantle: "#181825"
    readonly property color base: "#1e1e2e"
    readonly property color surface0: "#313244"
    readonly property color surface1: "#45475a"
    readonly property color overlay0: "#6c7086"
    readonly property color subtext0: "#a6adc8"
    readonly property color text: "#cdd6f4"
    readonly property color accent: "#cba6f7"
    readonly property color red: "#f38ba8"
    readonly property color yellow: "#f9e2af"
    readonly property color green: "#a6e3a1"

    // Matches Hyprland's decoration.rounding and general.gaps_out
    readonly property int radius: 10
    readonly property int gap: 9
    // Matches Hyprland's decoration.dim_special
    readonly property real scratchpadDim: 0.3
    readonly property int spacing: 8
    readonly property int padding: 12

    readonly property int barWidth: 44
    readonly property int itemSize: 32
    readonly property int popoutWidth: 300

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSmall: 11
    readonly property int fontNormal: 13
    readonly property int fontLarge: 16
    readonly property int iconSize: 18

    readonly property int duration: 130
    // Usage bars and graph scaling, slower so changes read as movement
    readonly property int meterDuration: 700
    readonly property int slide: 10
    readonly property int hoverCloseDelay: 250
}
