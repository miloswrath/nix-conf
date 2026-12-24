pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    readonly property int limit: 100
    readonly property bool doNotDisturb: Store.doNotDisturb
    readonly property var all: [...server.trackedNotifications.values].reverse()
    property var popups: []
    property int unread: 0

    // [{ app, items }], most recent app first
    readonly property var groups: {
        const byApp = new Map();
        for (const n of all) {
            const app = n.appName || "Other";
            if (!byApp.has(app))
                byApp.set(app, []);
            byApp.get(app).push(n);
        }
        return [...byApp].map(([app, items]) => ({
                    app,
                    items
                }));
    }

    function hidePopup(n: Notification): void {
        popups = popups.filter(p => p !== n);
    }

    function clear(items: var): void {
        for (const n of [...items])
            n.dismiss();
    }

    function setDoNotDisturb(on: bool): void {
        Store.doNotDisturb = on;
        if (on)
            popups = [];
    }

    NotificationServer {
        id: server

        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hidePopup(n));

            // Re-announced after a hot reload
            if (n.lastGeneration)
                return;

            if (!Ui.notificationsOpen) {
                root.unread++;
                if (!root.doNotDisturb || n.urgency === NotificationUrgency.Critical)
                    root.popups = [n, ...root.popups].slice(0, 5);
            }
            if (root.all.length > root.limit)
                root.all[root.all.length - 1].dismiss();
        }
    }

    Connections {
        function onNotificationsOpenChanged(): void {
            root.unread = 0;
            root.popups = [];
        }

        target: Ui
    }
}
