pragma Singleton

import Quickshell

// While enabled, every bar holds a Wayland idle inhibitor, which pauses the
// hypridle timers. Survives a hot reload but is always off after a restart.
Singleton {
    property alias enabled: persist.enabled

    PersistentProperties {
        id: persist

        property bool enabled: false

        reloadableId: "keepAlive"
    }
}
