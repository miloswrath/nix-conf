import QtQuick
import Quickshell
import qs.config

// Which popout is open on this screen. Hovering previews it, clicking pins it.
Scope {
    id: root

    property string current: ""
    property bool pinned: false
    property real centerY: 0
    property var trayItem: null

    // Hovers come from two windows, so closing waits for the pointer to cross.
    // Kept by name: the next icon reports its hover before the last one lets go.
    property string hoveredIcon: ""
    property bool panelHovered: false

    function show(name: string, y: real, item: var): void {
        trayItem = item ?? null;
        centerY = y;
        current = name;
    }

    function hover(name: string, y: real): void {
        hoveredIcon = name;
        if (!pinned)
            show(name, y, null);
    }

    function leave(name: string): void {
        if (hoveredIcon === name)
            hoveredIcon = "";
    }

    function toggle(name: string, y: real, item: var): void {
        if (pinned && current === name && trayItem === (item ?? null)) {
            close();
            return;
        }
        show(name, y, item);
        pinned = true;
    }

    function close(): void {
        pinned = false;
        current = "";
    }

    Timer {
        running: root.current !== "" && !root.pinned && root.hoveredIcon === "" && !root.panelHovered
        interval: Theme.hoverCloseDelay
        onTriggered: root.close()
    }
}
