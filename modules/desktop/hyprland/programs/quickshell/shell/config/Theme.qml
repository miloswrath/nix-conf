pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Colours of the current theme, from palettes.json, plus all sizes and timings
Singleton {
    id: root

    // Set by the Wallpapers service, the wallpaper's folder decides
    property string name: "catppuccin"
    readonly property var palettes: JSON.parse(palettesFile.text())
    readonly property var names: Object.keys(palettes)
    readonly property var colors: (palettes[name] ?? palettes.catppuccin).colors

    property color crust: colors.crust
    property color mantle: colors.mantle
    property color base: colors.base
    property color surface0: colors.surface0
    property color surface1: colors.surface1
    property color overlay0: colors.overlay0
    property color subtext0: colors.subtext0
    property color text: colors.text
    property color accent: colors.accent
    property color red: colors.red
    property color yellow: colors.yellow
    property color green: colors.green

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
    // Lockscreen cards, when locking and unlocking
    readonly property int lockDuration: 250
    // Colours, when the theme changes
    readonly property int themeDuration: 300
    // Usage bars and graph scaling, slower so changes read as movement
    readonly property int meterDuration: 700
    readonly property int slide: 10
    readonly property int hoverCloseDelay: 250

    Behavior on crust {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on mantle {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on base {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on surface0 {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on surface1 {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on overlay0 {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on subtext0 {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on text {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on accent {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on red {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on yellow {
        ColorAnimation {
            duration: root.themeDuration
        }
    }
    Behavior on green {
        ColorAnimation {
            duration: root.themeDuration
        }
    }

    FileView {
        id: palettesFile

        path: Quickshell.shellPath("config/palettes.json")
        blockLoading: true
    }
}
