import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls as QQC
import "../foundation" as Foundation

QQC.Popup {
    id: root

    property font selectedFont: Qt.font({ family: Qt.application.font.family, pointSize: 14 })
    property bool visionHud: false
    property Item visionSourceItem: null
    property bool reduceTransparency: Foundation.AppTheme.reduceTransparency
    property var _backdrop: null

    signal fontSelected(font newFont)

    readonly property color _fg: visionHud ? "#F5F7FA" : Foundation.AppTheme.paletteText
    readonly property color _mutedFg: visionHud ? Qt.rgba(1, 1, 1, 0.58) : Foundation.AppTheme.mutedText
    readonly property color _fieldBg: visionHud ? Qt.rgba(1, 1, 1, 0.12) : Foundation.AppTheme.fieldSurface
    readonly property color _fieldBorder: visionHud ? Qt.rgba(1, 1, 1, 0.22) : Foundation.AppTheme.border

    readonly property var _allFamilies: Qt.fontFamilies()
    property string _searchQuery: ""
    readonly property var _filteredFamilies: {
        const q = _searchQuery.trim().toLowerCase()
        if (q.length === 0) {
            return _allFamilies
        }
        return _allFamilies.filter(name => name.toLowerCase().indexOf(q) >= 0)
    }

    function refreshBackdrop() {
        const win = root.parent ? root.parent.Window.window : root.Window.window
        _backdrop = LiquidStyle.backdropForItem(root.parent, win)
    }

    function updateFontProperty(changes) {
        const next = Qt.font({
            family: changes.family !== undefined ? changes.family : selectedFont.family,
            pointSize: changes.pointSize !== undefined ? changes.pointSize : Math.max(6, selectedFont.pointSize),
            bold: changes.bold !== undefined ? changes.bold : selectedFont.bold,
            italic: changes.italic !== undefined ? changes.italic : selectedFont.italic
        })
        selectedFont = next
        fontSelected(next)
    }

    onParentChanged: Qt.callLater(refreshBackdrop)
    onAboutToShow: {
        refreshBackdrop()
        _searchQuery = ""
        searchField.text = ""
        const idx = _filteredFamilies.indexOf(selectedFont.family)
        if (idx >= 0) {
            familyList.positionViewAtIndex(idx, ListView.Center)
        }
    }
    Component.onCompleted: Qt.callLater(refreshBackdrop)

    width: 276
    padding: 12
    margins: 8
    modal: false
    focus: true
    popupType: QQC.Popup.Item
    closePolicy: QQC.Popup.CloseOnEscape | QQC.Popup.CloseOnPressOutsideParent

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

    contentItem: ColumnLayout {
        spacing: 8

        // Search filter
        QQC.TextField {
            id: searchField
            Layout.fillWidth: true
            implicitHeight: 28
            font.pixelSize: 13
            color: root._fg
            selectByMouse: true
            placeholderText: "Search fonts…"
            placeholderTextColor: root._mutedFg
            verticalAlignment: TextInput.AlignVCenter
            leftPadding: 10
            rightPadding: 10
            background: Rectangle {
                radius: 8
                color: root._fieldBg
                border.width: 1
                border.color: searchField.activeFocus ? Foundation.AppTheme.accent : root._fieldBorder
            }
            onTextChanged: root._searchQuery = text
        }

        // Scrollable font family list
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 168
            radius: 8
            clip: true
            color: root.visionHud ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.03)
            border.width: 1
            border.color: root._fieldBorder

            ListView {
                id: familyList
                anchors.fill: parent
                anchors.margins: 4
                clip: true
                spacing: 2
                model: root._filteredFamilies
                QQC.ScrollBar.vertical: QQC.ScrollBar { policy: QQC.ScrollBar.AsNeeded }

                delegate: Item {
                    required property string modelData
                    readonly property bool selected: modelData === root.selectedFont.family
                    width: familyList.width - 8
                    height: 28

                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        color: selected
                            ? (root.visionHud ? Qt.rgba(1, 1, 1, 0.22) : Qt.alpha(Foundation.AppTheme.accent, 0.18))
                            : rowMouse.containsMouse
                                ? (root.visionHud ? Qt.rgba(1, 1, 1, 0.12) : Qt.alpha(Foundation.AppTheme.paletteText, 0.06))
                                : "transparent"
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        spacing: 6

                        VectorIcon {
                            visible: selected
                            width: 13
                            height: 13
                            name: "check"
                            color: root.visionHud ? "#FFFFFF" : Foundation.AppTheme.accent
                        }

                        Text {
                            Layout.fillWidth: true
                            text: modelData
                            font.family: modelData
                            font.pixelSize: 13
                            color: root._fg
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.updateFontProperty({ family: modelData })
                    }
                }
            }
        }

        // Point size + Bold / Italic toggles
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            LiquidSpinBox {
                Layout.fillWidth: true
                visionHud: root.visionHud
                from: 6
                to: 144
                stepSize: 1
                value: Math.max(6, Math.round(root.selectedFont.pointSize > 0 ? root.selectedFont.pointSize : 14))
                textFromValue: v => v + " pt"
                valueFromText: text => parseInt(text, 10) || 14
                onValueModified: root.updateFontProperty({ pointSize: value })
            }

            Rectangle {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                radius: 8
                color: root.selectedFont.bold
                    ? (root.visionHud ? Qt.rgba(1, 1, 1, 0.90) : Foundation.AppTheme.accent)
                    : boldMouse.containsMouse ? root._fieldBg : "transparent"
                border.width: 1
                border.color: root.selectedFont.bold ? "transparent" : root._fieldBorder

                Text {
                    anchors.centerIn: parent
                    text: "B"
                    font.pixelSize: 13
                    font.bold: true
                    color: root.selectedFont.bold
                        ? (root.visionHud ? "#1C1E24" : Foundation.AppTheme.accentText)
                        : root._fg
                }
                MouseArea {
                    id: boldMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.updateFontProperty({ bold: !root.selectedFont.bold })
                }
            }

            Rectangle {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                radius: 8
                color: root.selectedFont.italic
                    ? (root.visionHud ? Qt.rgba(1, 1, 1, 0.90) : Foundation.AppTheme.accent)
                    : italicMouse.containsMouse ? root._fieldBg : "transparent"
                border.width: 1
                border.color: root.selectedFont.italic ? "transparent" : root._fieldBorder

                Text {
                    anchors.centerIn: parent
                    text: "I"
                    font.pixelSize: 13
                    font.italic: true
                    color: root.selectedFont.italic
                        ? (root.visionHud ? "#1C1E24" : Foundation.AppTheme.accentText)
                        : root._fg
                }
                MouseArea {
                    id: italicMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.updateFontProperty({ italic: !root.selectedFont.italic })
                }
            }
        }

        // Live preview strip
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            radius: 8
            color: root.visionHud ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.04)
            border.width: 1
            border.color: root._fieldBorder

            Text {
                anchors.centerIn: parent
                width: parent.width - 16
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: "AaBbCc 123"
                font: root.selectedFont
                color: root._fg
            }
        }
    }
}
