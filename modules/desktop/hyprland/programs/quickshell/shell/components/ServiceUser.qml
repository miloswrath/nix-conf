import QtQuick

// Keeps an on-demand service polling for as long as this item exists
QtObject {
    required property var service

    Component.onCompleted: service.users++
    Component.onDestruction: service.users--
}
