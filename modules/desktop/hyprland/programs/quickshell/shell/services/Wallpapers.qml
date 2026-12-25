pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Qt.labs.folderlistmodel
import qs.config

// Wallpapers live in one folder per theme, and picking one selects its theme.
// Each folder has an allowlist.txt with one file name per line. The picker hides
// everything that isn't listed until Ctrl+Shift+S is held.
Singleton {
    id: root

    readonly property string directory: Quickshell.env("QS_SOLO_WALLPAPERS") || `${Quickshell.env("HOME")}/NixOS/modules/themes/wallpapers-ca`
    readonly property string previews: (Quickshell.env("XDG_CACHE_HOME") || `${Quickshell.env("HOME")}/.cache`) + "/qs-solo/thumbnails"
    readonly property string current: Store.wallpaper || `${directory}/catppuccin/forest-city.png`
    readonly property string theme: {
        const folder = current.split("/").slice(-2)[0];
        return Theme.names.includes(folder) ? folder : "catppuccin";
    }

    // The picker uses preview, selection always uses the original path.
    function list(theme: string): var {
        for (let i = 0; i < folders.count; i++) {
            const folder = folders.objectAt(i);
            if (folder?.modelData === theme)
                return folder.wallpapers;
        }
        return [];
    }

    function set(path: string): void {
        Store.wallpaper = path;
    }

    function reset(): void {
        Store.wallpaper = "";
    }

    // Everything outside the shell, see modules/themes/dynamic
    function applyTheme(): void {
        Theme.name = theme;
        Quickshell.execDetached(["theme-switch", theme]);
    }

    onThemeChanged: applyTheme()
    Component.onCompleted: applyTheme()

    Instantiator {
        id: folders

        model: Theme.names

        delegate: Scope {
            id: folder

            required property string modelData
            readonly property var allowed: allowlist.text().split("\n").map(line => line.trim())
            readonly property var previewDates: {
                const dates = {};
                for (let i = 0; i < cached.count; i++)
                    dates[cached.get(i, "filePath")] = cached.get(i, "fileModified");
                return dates;
            }
            readonly property var wallpapers: {
                const out = [];
                for (let i = 0; i < files.count; i++) {
                    const path = files.get(i, "filePath");
                    const preview = `${root.previews}/${folder.modelData}/${files.get(i, "fileName")}.png`;
                    const fresh = previewDates[preview] >= files.get(i, "fileModified");
                    out.push({
                        name: files.get(i, "fileBaseName"),
                        path,
                        preview: fresh ? preview : path,
                        listed: allowed.includes(files.get(i, "fileName"))
                    });
                }
                return out;
            }

            FolderListModel {
                id: cached

                folder: `file://${root.previews}/${folder.modelData}`
                nameFilters: ["*.png"]
                showDirs: false
            }

            FolderListModel {
                id: files

                folder: `file://${root.directory}/${folder.modelData}`
                nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
                showDirs: false
            }

            FileView {
                id: allowlist

                path: `${root.directory}/${folder.modelData}/allowlist.txt`
                blockLoading: true
                watchChanges: true
                printErrors: false
                onFileChanged: reload()
            }
        }
    }
}
