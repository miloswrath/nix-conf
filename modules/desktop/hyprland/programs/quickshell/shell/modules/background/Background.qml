import Quickshell
import Quickshell.Wayland
import qs.config
import qs.components

PanelWindow {
    id: root

    WlrLayershell.namespace: "qs-solo-background"
    WlrLayershell.layer: WlrLayer.Background
    exclusionMode: ExclusionMode.Ignore
    color: Theme.crust

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    Wallpaper {
        width: root.width
        height: root.height
        pixelRatio: root.devicePixelRatio
    }
}
