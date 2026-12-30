import QtQuick
import Kos.Ui

// One host per surface. The portable control owns the action list, actual
// layout and fallback hit targets. The optional platform owns negotiation.
KosWindowControls {
    id: root
    circleSize: 14
    buttonWidth: 22
    buttonHeight: 22
    spacing: 6
    maximizeMode: true
    property Component platformComponent: Qt.createComponent("qrc:/kos/platform/NativeWindowControls.qml")
    readonly property var platformSlot: platform.item
    readonly property bool platformReady: platform.status === Loader.Ready && !!platformSlot
    readonly property bool compositorActive: platformReady && platformSlot.active === true
    externalDrawing: compositorActive
    hoverGlyphs: platformReady && platformSlot.supported ? platformSlot.hoverGlyphs : true

    Loader {
        id: platform
        // Never participate in Row geometry or hit testing.
        visible: false
        sourceComponent: root.platformComponent?.status === Component.Ready ? root.platformComponent : null
        onLoaded: {
            item.buttons = Qt.binding(() => root.buttonLayout)
            item.enabled = Qt.binding(() => root.maximizeMode || root.actions.indexOf("maximize") < 0)
            item.target = root
        }
    }
}
