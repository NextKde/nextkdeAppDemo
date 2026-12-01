import QtQuick
import QtQuick.Window
import QtQuick.Controls as QQC
import "../foundation" as Foundation

QQC.Menu {
    id: root

    property var _backdrop: null
    property Item visionSourceItem: null
    property bool reduceTransparency: Foundation.AppTheme.reduceTransparency
    property bool visionHud: {
        for (let p = root.parent; p; p = p.parent) {
            if (p.visionHud === true) {
                return true
            }
            if (p.visionSourceItem !== undefined) {
                return p.visionSourceItem !== null
            }
        }
        return false
    }

    function refreshBackdrop() {
        const win = root.parent ? root.parent.Window.window : root.Window.window
        _backdrop = LiquidStyle.backdropForItem(root.parent, win)
    }

    Component.onCompleted: Qt.callLater(refreshBackdrop)
    onParentChanged: Qt.callLater(refreshBackdrop)
    onAboutToShow: refreshBackdrop()
    onOpened: refreshBackdrop()

    width: 240
    padding: 6
    popupType: QQC.Popup.Item
    palette.windowText: visionHud ? "#F5F7FA" : Foundation.AppTheme.paletteText
    palette.text: visionHud ? "#F5F7FA" : Foundation.AppTheme.paletteText
    palette.buttonText: visionHud ? "#F5F7FA" : Foundation.AppTheme.paletteText
    palette.base: Foundation.AppTheme.contentBackground
    palette.button: Foundation.AppTheme.controlBackground
    delegate: LiquidMenuItem {}

    Binding {
        target: root.contentItem
        property: "highlight"
        value: null
    }

    background: Item {
        VisionGlass {
            anchors.fill: parent
            visible: root.visionHud
            sourceItem: root.visionSourceItem ? root.visionSourceItem : (root._backdrop ? root._backdrop.sourceItem : null)
            radius: 14
            reduceTransparency: root.reduceTransparency
        }
        LiquidPanelSurface {
            anchors.fill: parent
            visible: !root.visionHud
            cornerRadius: 14
            backdrop: root._backdrop
            reduceTransparency: root.reduceTransparency
            tintColor: Foundation.AppTheme.contentBackground
        }
    }
}
