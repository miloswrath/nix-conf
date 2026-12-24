pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Small settings that survive a restart, in ~/.local/state/qs-solo
Singleton {
    property alias wallpaper: data.wallpaper
    property alias launches: data.launches
    property alias doNotDisturb: data.doNotDisturb

    FileView {
        path: `${Quickshell.env("HOME")}/.local/state/qs-solo/state.json`
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: data

            property string wallpaper: ""
            property var launches: ({})
            property bool doNotDisturb: false
        }
    }
}
