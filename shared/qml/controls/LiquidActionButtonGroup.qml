import QtQuick
import QtQuick.Controls
import QtQuick.Window
import "../foundation" as Foundation

// A shared surface for adjacent icon actions. The host owns each action.
Item {
    id: root

    property var icons: []
    property var labels: []
    property var objectNames: []
    property var enabledActions: []
    property var checkedActions: []
    property int buttonSize: LiquidStyle.toolbarButtonHeight
    property real iconSize: LiquidStyle.toolbarIconSize
    property bool stacked: false
    property bool vertical: false
    property bool materialForm: ControlForm.materialForm
    property LiquidBackdrop backdrop: LiquidStyle.backdropForItem(root, root.Window.window)
    property color surfaceColor: Foundation.AppTheme.controlBackground
    property color dividerColor: Foundation.AppTheme.border

    signal triggered(int index)

    readonly property int count: icons.length
    readonly property int cellWidth: stacked ? 52 : buttonSize
    readonly property int cellHeight: stacked ? 38 : buttonSize

    implicitWidth: vertical ? cellWidth : count * cellWidth
    implicitHeight: vertical ? count * cellHeight : cellHeight
    clip: true

    // One shared material keeps the buttons visually joined.
    LiquidActionButton {
        anchors.fill: parent
        enabled: false
        Accessible.ignored: true
        materialForm: root.materialForm
        backdrop: root.backdrop
        surfaceColor: root.surfaceColor
        cornerRadius: root.stacked ? Math.min(width, height) / 2
            : (root.materialForm ? 6 : Math.min(width, height) / 2)
    }

    Grid {
        anchors.fill: parent
        columns: root.vertical ? 1 : Math.max(1, root.count)
        rows: root.vertical ? Math.max(1, root.count) : 1
        spacing: 0

        Repeater {
            model: root.count
            delegate: Item {
                required property int index
                readonly property bool isChecked: root.checkedActions.length > index && root.checkedActions[index] === true
                width: root.cellWidth
                height: root.cellHeight

                LiquidActionButton {
                    id: action
                    objectName: (root.objectNames.length > index && root.objectNames[index]) ? String(root.objectNames[index]) : ""
                    anchors.fill: parent
                    enabled: root.enabledActions[index] !== false
                    materialForm: true
                    flat: true
                    surfaceColor: "transparent"
                    cornerRadius: 0
                    focusRingColor: "transparent"
                    iconOnly: !root.stacked
                    stacked: root.stacked
                    stackedText: root.labels[index] || ""
                    iconName: root.icons[index]
                    iconSize: root.iconSize
                    iconColor: isChecked ? "#FFFFFF"
                        : !enabled ? Foundation.AppTheme.disabledText
                        : root.materialForm
                            ? (Foundation.AppTheme.dark ? Foundation.AppTheme.text : "#000000")
                            : (Foundation.AppTheme.dark ? "#D6D6DA" : "#55555A")
                    // Extend the inner end past its cell and clip it there:
                    // only the group's two outside ends remain rounded.
                    background: Item {
                        clip: true
                        Rectangle {
                            readonly property bool outerEnd: index === 0 || index === root.count - 1
                            readonly property real endRadius: root.stacked ? Math.min(parent.width, parent.height) / 2
                                : (root.materialForm ? 6 : Math.min(parent.width, parent.height) / 2)
                            radius: outerEnd ? endRadius : 0
                            x: !root.vertical && index > 0 && index === root.count - 1 ? -radius : 0
                            y: root.vertical && index > 0 && index === root.count - 1 ? -radius : 0
                            width: parent.width + (!root.vertical && outerEnd && root.count > 1 ? radius : 0)
                            height: parent.height + (root.vertical && outerEnd && root.count > 1 ? radius : 0)
                            color: isChecked ? Foundation.AppTheme.accent : Foundation.AppTheme.text
                            opacity: !action.enabled ? 0
                                : isChecked ? (action.down ? 0.96 : action.hovered ? 0.92 : 0.85)
                                : action.down ? .13 : action.hovered ? .07 : 0
                            antialiasing: true
                        }
                    }
                    Accessible.name: root.labels[index] || root.icons[index]
                    Foundation.KosToolTip { target: action; text: action.Accessible.name }
                    onClicked: root.triggered(index)
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: 4
                    color: "transparent"
                    border.width: 2
                    border.color: Foundation.AppTheme.focusRing
                    visible: root.materialForm && action.activeFocus
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: root.vertical ? parent.top : undefined
                    anchors.verticalCenter: root.vertical ? undefined : parent.verticalCenter
                    anchors.horizontalCenter: root.vertical ? parent.horizontalCenter : undefined
                    width: root.vertical ? parent.width - 10 : 1
                    height: root.vertical ? 1 : parent.height - 10
                    color: root.dividerColor
                    visible: index > 0
                }
            }
        }
    }
}
