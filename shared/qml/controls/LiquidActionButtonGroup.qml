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
    property var menuActions: []
    property int buttonSize: LiquidStyle.toolbarButtonHeight
    property real iconSize: LiquidStyle.toolbarIconSize
    property bool stacked: false
    property bool vertical: false
    property bool showDividers: true
    property bool shadowEnabled: false
    property bool materialForm: ControlForm.materialForm
    property LiquidBackdrop backdrop: LiquidStyle.backdropForItem(root, root.Window.window)
    property color surfaceColor: Foundation.AppTheme.controlBackground
    property real fillOpacity: LiquidStyle.controlFillOpacity
    property color dividerColor: Foundation.AppTheme.border
    property color normalIconColor: Foundation.AppTheme.dark ? "#F5F7FA" : "#14161A"

    signal triggered(int index)

    readonly property int count: icons.length
    readonly property int cellWidth: stacked ? 52 : buttonSize
    readonly property int cellHeight: stacked ? 38 : buttonSize

    implicitWidth: vertical ? cellWidth : actionGrid.implicitWidth
    implicitHeight: vertical ? actionGrid.implicitHeight : cellHeight

    // One shared material keeps the buttons visually joined.
    LiquidActionButton {
        anchors.fill: parent
        enabled: false
        Accessible.ignored: true
        materialForm: root.materialForm
        backdrop: root.backdrop
        shadowEnabled: root.shadowEnabled
        surfaceColor: root.surfaceColor
        fillOpacity: root.fillOpacity
        cornerRadius: root.stacked ? Math.min(width, height) / 2
            : (root.materialForm ? 6 : Math.min(width, height) / 2)
    }

    Grid {
        id: actionGrid
        anchors.fill: parent
        columns: root.vertical ? 1 : Math.max(1, root.count)
        rows: root.vertical ? Math.max(1, root.count) : 1
        spacing: 0

        Repeater {
            model: root.count
            delegate: Item {
                required property int index
                readonly property bool isChecked: root.checkedActions.length > index && root.checkedActions[index] === true
                readonly property bool hasMenu: root.menuActions.length > index && root.menuActions[index] === true
                width: root.vertical ? root.cellWidth : (hasMenu ? root.cellWidth + 10 : root.cellWidth)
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
                    hasMenu: parent.hasMenu
                    stacked: root.stacked
                    stackedText: root.labels[index] || ""
                    iconName: root.icons[index]
                    iconSize: root.iconSize
                    iconColor: isChecked ? "#FFFFFF"
                        : !enabled ? Foundation.AppTheme.disabledText
                        : root.normalIconColor
                    background: Item {
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 3
                            radius: Math.min(width, height) / 2
                            color: isChecked ? Foundation.AppTheme.accent : Foundation.AppTheme.text
                            opacity: !action.enabled ? 0
                                : isChecked ? (action.down ? 0.96 : 0.92)
                                : action.down ? 0.14 : action.hovered ? 0.08 : 0
                            antialiasing: true
                        }
                    }
                    Accessible.name: root.labels[index] || root.icons[index]
                    Foundation.KosToolTip { target: action; text: action.Accessible.name }
                    onClicked: root.triggered(index)
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3
                    radius: Math.min(width, height) / 2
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
                    visible: root.showDividers && index > 0
                }
            }
        }
    }
}
