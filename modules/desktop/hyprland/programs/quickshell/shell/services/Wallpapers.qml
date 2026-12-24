pragma Singleton

import QtQuick
import Quickshell
import Qt.labs.folderlistmodel

Singleton {
    readonly property string directory: Quickshell.env("QS_SOLO_WALLPAPERS") || `${Quickshell.env("HOME")}/NixOS/modules/themes/wallpapers-ca`
    readonly property string current: Store.wallpaper || `${directory}/forest-city.png`

    // [{ name, path }]
    readonly property var list: {
        const out = [];
        for (let i = 0; i < folder.count; i++)
            out.push({
                name: folder.get(i, "fileBaseName"),
                path: folder.get(i, "filePath")
            });
        return out;
    }

    function set(path: string): void {
        Store.wallpaper = path;
    }

    function reset(): void {
        Store.wallpaper = "";
    }

    FolderListModel {
        id: folder

        folder: `file://${directory}`
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
        showDirs: false
    }
}
