import QtQuick
import qs.components

// Bar icon tied to a popout
IconButton {
    id: root

    required property string name
    required property PopoutState popout

    function centerY(): real {
        return mapToItem(null, 0, height / 2).y;
    }

    active: popout.pinned && popout.current === name

    onHoveredChanged: {
        if (hovered)
            popout.hover(name, centerY());
        else
            popout.leave(name);
    }
    onClicked: popout.toggle(name, centerY(), null)
}
