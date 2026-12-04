import QtQuick
import QtQuick.Window
import QtQuick.Controls as QQC
import "../foundation" as Foundation

QQC.Menu {
    id: root

    property var _backdrop: null
    property Item visionSourceItem: null
    property bool reduceTransparency: Foundation.AppTheme.reduceTransparency
    property Item anchorItem: null
    property string preferredSide: "bottom"
    property bool alignRight: false
    property real anchorGap: 6
    property real viewportMargin: 8
    property bool smartPlacement: true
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

    function positionRelativeToAnchor() {
        if (!root.smartPlacement) {
            return
        }
        if (root.parent && (root.parent instanceof QQC.Menu || root.parent instanceof QQC.MenuItem || root.parent.subMenu === root)) {
            return
        }
        const anchor = root.anchorItem || root.parent
        if (!anchor || typeof anchor.mapToItem !== "function") {
            return
        }
        const win = anchor.Window.window || root.Window.window
        if (!win) {
            return
        }
        const origin = anchor.mapToItem(null, 0, 0)
        const viewW = win.width
        const viewH = win.height
        const spaceBelow = Math.max(0, viewH - (origin.y + anchor.height) - root.anchorGap - root.viewportMargin)
        const spaceAbove = Math.max(0, origin.y - root.anchorGap - root.viewportMargin)
        const listH = root.contentItem && root.contentItem.contentHeight > 0
            ? root.contentItem.contentHeight + root.topPadding + root.bottomPadding
            : root.implicitHeight
        const naturalH = Math.max(40, listH)
        const openAbove = root.preferredSide === "top"
            ? (spaceAbove >= naturalH || spaceAbove >= spaceBelow)
            : (spaceBelow < naturalH && spaceAbove > spaceBelow)
        const targetH = Math.max(40, Math.min(naturalH, openAbove ? spaceAbove : spaceBelow))
        root.height = targetH
        const sceneY = openAbove
            ? (origin.y - targetH - root.anchorGap)
            : (origin.y + anchor.height + root.anchorGap)
        const preferredX = (root.alignRight || (origin.x + root.width > viewW - root.viewportMargin))
            ? (origin.x + anchor.width - root.width)
            : origin.x
        const sceneX = Math.max(root.viewportMargin, Math.min(preferredX, Math.max(root.viewportMargin, viewW - root.width - root.viewportMargin)))
        if (root.parent && typeof root.parent.mapFromItem === "function") {
            const localPos = root.parent.mapFromItem(null, sceneX, sceneY)
            root.x = Math.round(localPos.x)
            root.y = Math.round(localPos.y)
        } else {
            root.x = Math.round(sceneX)
            root.y = Math.round(sceneY)
        }
    }

    Component.onCompleted: Qt.callLater(refreshBackdrop)
    onParentChanged: Qt.callLater(refreshBackdrop)
    onAboutToShow: {
        refreshBackdrop()
        positionRelativeToAnchor()
    }
    onOpened: {
        refreshBackdrop()
        Qt.callLater(positionRelativeToAnchor)
    }
    onImplicitHeightChanged: if (root.visible) Qt.callLater(positionRelativeToAnchor)

    width: 240
    padding: 6
    margins: viewportMargin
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
