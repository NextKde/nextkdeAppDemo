import QtQuick
import QtQuick.Controls as QQC
import "../foundation" as Foundation

QQC.MenuItem {
    id: root

    property string symbol: ""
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
    palette.windowText: enabled ? fgColor : disabledFgColor
    palette.text: enabled ? fgColor : disabledFgColor

    contentItem: Item {
        implicitWidth: label.implicitWidth + 24 + (root.subMenu ? 18 : 0)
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
            anchors.rightMargin: root.subMenu ? 18 : 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            font: root.font
            color: root.enabled ? root.fgColor : root.disabledFgColor
            elide: Text.ElideRight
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
