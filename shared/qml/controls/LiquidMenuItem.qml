import QtQuick
import QtQuick.Controls as QQC
import "../foundation" as Foundation

QQC.MenuItem {
    id: root

    property string symbol: ""
    property bool hasSubMenu: false
    readonly property bool showsSubMenu: Boolean(root.subMenu) || root.hasSubMenu
    readonly property bool visionHud: (menu && menu.visionHud === true)
    readonly property color fgColor: visionHud ? "#F5F7FA" : Foundation.AppTheme.paletteText
    readonly property color disabledFgColor: visionHud ? Qt.rgba(1, 1, 1, 0.36) : Foundation.AppTheme.disabledText
    readonly property string resolvedIcon: symbol.length > 0 ? symbol : icon.name
    readonly property bool hasIcon: resolvedIcon.length > 0 || (checkable && checked)

    implicitHeight: 30
    implicitWidth: Math.max(120, implicitContentWidth + leftPadding + rightPadding)
    leftPadding: 8
    rightPadding: 8
    font.pixelSize: 13
    font.weight: Font.Normal
    indicator: null
    arrow: null
    palette.windowText: enabled ? fgColor : disabledFgColor
    palette.text: enabled ? fgColor : disabledFgColor

    contentItem: Item {
        implicitWidth: label.implicitWidth + 24 + (root.showsSubMenu ? 18 : 0)
        implicitHeight: 20

        VectorIcon {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            visible: root.hasIcon
            name: root.resolvedIcon.length > 0 ? root.resolvedIcon : "check"
            color: root.enabled ? root.fgColor : root.disabledFgColor
        }

        Text {
            id: label
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: root.showsSubMenu ? 18 : 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            font: root.font
            color: root.enabled ? root.fgColor : root.disabledFgColor
            elide: Text.ElideRight
        }

        VectorIcon {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 12
            height: 12
            size: 12
            visible: root.showsSubMenu
            name: "chevron_right"
            color: root.enabled ? root.fgColor : root.disabledFgColor
            opacity: root.enabled ? 0.65 : 1
        }
    }

    background: Rectangle {
        radius: 8
        color: root.down ? Qt.alpha(root.fgColor, root.visionHud ? 0.22 : 0.13)
            : (root.checked && !root.visionHud) ? Qt.alpha(root.fgColor, 0.13)
            : root.highlighted || root.hovered ? Qt.alpha(root.fgColor, root.visionHud ? 0.16 : 0.08)
            : "transparent"
    }
}
