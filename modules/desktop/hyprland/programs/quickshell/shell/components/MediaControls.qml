import QtQuick
import Quickshell.Services.Mpris
import qs.config

Row {
    id: root

    required property MprisPlayer player

    spacing: Theme.spacing

    IconButton {
        icon: "\u{f04ae}"
        enabled: root.player?.canGoPrevious ?? false
        opacity: enabled ? 1 : 0.4
        onClicked: root.player.previous()
    }

    IconButton {
        icon: root.player?.isPlaying ? "\u{f03e4}" : "\u{f040a}"
        active: true
        enabled: root.player?.canTogglePlaying ?? false
        onClicked: root.player.togglePlaying()
    }

    IconButton {
        icon: "\u{f04ad}"
        enabled: root.player?.canGoNext ?? false
        opacity: enabled ? 1 : 0.4
        onClicked: root.player.next()
    }
}
