pragma Singleton

import Quickshell

// One Markdown file per day, YYYY-MM-DD.md, the name Obsidian uses for daily notes
Singleton {
    readonly property string directory: Quickshell.env("QS_SOLO_CALENDAR") || `${Quickshell.env("HOME")}/notes/calendar`

    function key(date: date): string {
        return Qt.formatDate(date, "yyyy-MM-dd");
    }
}
