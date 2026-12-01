import QtQuick
import QtQuick.Controls
import "../foundation" as Foundation

SpinBox {
    id: root

    property bool visionHud: false

    readonly property color _fg: visionHud ? "#F5F7FA" : Foundation.AppTheme.paletteText
    readonly property color _disabledFg: visionHud ? Qt.rgba(1, 1, 1, 0.36) : Foundation.AppTheme.disabledText
    readonly property color _bgColor: visionHud ? Qt.rgba(1, 1, 1, 0.12) : Foundation.AppTheme.fieldSurface
    readonly property color _borderColor: activeFocus
        ? Foundation.AppTheme.accent
        : (visionHud ? Qt.rgba(1, 1, 1, 0.22) : Foundation.AppTheme.border)

    implicitHeight: LiquidStyle.toolbarButtonHeight
    implicitWidth: Math.max(112, contentItem.implicitWidth + leftPadding + rightPadding)
    leftPadding: down.indicator ? down.indicator.width + 6 : 28
    rightPadding: up.indicator ? up.indicator.width + 6 : 28
    topPadding: 0
    bottomPadding: 0
    font.pixelSize: 13
    palette.text: _fg
    palette.buttonText: _fg
    palette.windowText: _fg

    contentItem: TextInput {
        z: 2
        text: root.displayText
        font: root.font
        color: root.enabled ? root._fg : root._disabledFg
        selectionColor: Foundation.AppTheme.accent
        selectedTextColor: Foundation.AppTheme.accentText
        horizontalAlignment: Qt.AlignHCenter
        verticalAlignment: Qt.AlignVCenter
        readOnly: !root.editable
        validator: root.validator
        inputMethodHints: root.inputMethodHints
        selectByMouse: true
    }

    down.indicator: Rectangle {
        x: 2
        y: 2
        width: root.height - 4
        height: root.height - 4
        radius: 6
        color: root.down.pressed
            ? (root.visionHud ? Qt.rgba(1, 1, 1, 0.22) : Qt.alpha(Foundation.AppTheme.paletteText, 0.14))
            : root.down.hovered
                ? (root.visionHud ? Qt.rgba(1, 1, 1, 0.14) : Qt.alpha(Foundation.AppTheme.paletteText, 0.08))
                : "transparent"
        Text {
            anchors.centerIn: parent
            text: "−"
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.enabled && root.value > root.from ? root._fg : root._disabledFg
        }
    }

    up.indicator: Rectangle {
        x: root.width - width - 2
        y: 2
        width: root.height - 4
        height: root.height - 4
        radius: 6
        color: root.up.pressed
            ? (root.visionHud ? Qt.rgba(1, 1, 1, 0.22) : Qt.alpha(Foundation.AppTheme.paletteText, 0.14))
            : root.up.hovered
                ? (root.visionHud ? Qt.rgba(1, 1, 1, 0.14) : Qt.alpha(Foundation.AppTheme.paletteText, 0.08))
                : "transparent"
        Text {
            anchors.centerIn: parent
            text: "+"
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.enabled && root.value < root.to ? root._fg : root._disabledFg
        }
    }

    background: Rectangle {
        radius: 8
        color: root._bgColor
        border.width: 1
        border.color: root._borderColor
    }
}
