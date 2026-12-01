import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls as QQC
import "../foundation" as Foundation

QQC.Popup {
    id: root

    property color selectedColor: "#FF3B30"
    property bool showAlpha: true
    property bool visionHud: false
    property Item visionSourceItem: null
    property bool reduceTransparency: Foundation.AppTheme.reduceTransparency
    property var _backdrop: null

    signal colorSelected(color newColor)

    property real _hue: 0
    property real _sat: 1
    property real _val: 1
    property real _alpha: 1
    property bool _internalUpdate: false

    readonly property color _fg: visionHud ? "#F5F7FA" : Foundation.AppTheme.paletteText
    readonly property color _mutedFg: visionHud ? Qt.rgba(1, 1, 1, 0.58) : Foundation.AppTheme.mutedText
    readonly property color _fieldBg: visionHud ? Qt.rgba(1, 1, 1, 0.12) : Foundation.AppTheme.fieldSurface
    readonly property color _fieldBorder: visionHud ? Qt.rgba(1, 1, 1, 0.22) : Foundation.AppTheme.border

    readonly property var presetColors: [
        "#FF3B30", "#FF9500", "#FFCC00", "#34C759", "#00C7BE", "#007AFF", "#AF52DE", "#FF2D55",
        "#FFFFFF", "#D1D1D6", "#8E8E93", "#48484A", "#1C1C1E", "#000000", "#8B5CF6", "#A2845E"
    ]

    function clamp01(v) {
        return Math.max(0, Math.min(1, v))
    }

    function refreshBackdrop() {
        const win = root.parent ? root.parent.Window.window : root.Window.window
        _backdrop = LiquidStyle.backdropForItem(root.parent, win)
    }

    function syncFromColor(c) {
        const r = clamp01(c.r)
        const g = clamp01(c.g)
        const b = clamp01(c.b)
        const max = Math.max(r, g, b)
        const min = Math.min(r, g, b)
        const d = max - min
        let h = _hue
        if (d > 1e-5) {
            if (max === r) {
                h = ((g - b) / d + (g < b ? 6 : 0)) / 6
            } else if (max === g) {
                h = ((b - r) / d + 2) / 6
            } else {
                h = ((r - g) / d + 4) / 6
            }
        }
        const s = max <= 1e-5 ? 0 : d / max
        const v = max
        _hue = h
        _sat = s
        _val = v
        _alpha = clamp01(c.a)
        if (!hexInput.activeFocus) {
            hexInput.text = formatHex(c)
        }
    }

    function formatHex(c) {
        const byteHex = v => Math.round(clamp01(v) * 255).toString(16).toUpperCase().padStart(2, "0")
        const rgb = "#" + byteHex(c.r) + byteHex(c.g) + byteHex(c.b)
        if (root.showAlpha && Math.round(clamp01(c.a) * 255) < 255) {
            return "#" + byteHex(c.a) + rgb.slice(1)
        }
        return rgb
    }

    function commitHsva(h, s, v, a) {
        _internalUpdate = true
        _hue = clamp01(h)
        _sat = clamp01(s)
        _val = clamp01(v)
        _alpha = clamp01(a)
        const next = Qt.hsva(_hue, _sat, _val, root.showAlpha ? _alpha : 1.0)
        selectedColor = next
        if (!hexInput.activeFocus) {
            hexInput.text = formatHex(next)
        }
        colorSelected(next)
        _internalUpdate = false
    }

    function applyHexString(text) {
        const trimmed = String(text).trim()
        const normalized = trimmed.startsWith("#") ? trimmed : "#" + trimmed
        if (/^#[0-9a-fA-F]{6}$/.test(normalized) || (root.showAlpha && /^#[0-9a-fA-F]{8}$/.test(normalized))) {
            const parsed = Qt.color(normalized)
            _internalUpdate = true
            selectedColor = parsed
            syncFromColor(parsed)
            colorSelected(parsed)
            _internalUpdate = false
        }
    }

    onSelectedColorChanged: {
        if (!_internalUpdate) {
            syncFromColor(selectedColor)
        }
    }
    onParentChanged: Qt.callLater(refreshBackdrop)
    onAboutToShow: {
        refreshBackdrop()
        syncFromColor(selectedColor)
    }
    Component.onCompleted: {
        Qt.callLater(refreshBackdrop)
        syncFromColor(selectedColor)
    }

    width: 248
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
        spacing: 10

        // Curated preset swatches (2 rows x 8)
        GridLayout {
            Layout.fillWidth: true
            columns: 8
            rowSpacing: 6
            columnSpacing: 6
            Repeater {
                model: root.presetColors
                delegate: Item {
                    required property string modelData
                    readonly property color swatch: Qt.color(modelData)
                    readonly property bool isCurrent:
                        Math.abs(swatch.r - root.selectedColor.r) < 0.02
                        && Math.abs(swatch.g - root.selectedColor.g) < 0.02
                        && Math.abs(swatch.b - root.selectedColor.b) < 0.02
                        && (!root.showAlpha || root.selectedColor.a > 0.95)
                    Layout.preferredWidth: 22
                    Layout.preferredHeight: 22

                    Rectangle {
                        anchors.centerIn: parent
                        width: 22
                        height: 22
                        radius: 11
                        color: swatch
                        border.width: isCurrent ? 2 : 1
                        border.color: isCurrent
                            ? (root.visionHud ? "#FFFFFF" : Foundation.AppTheme.accent)
                            : Qt.rgba(0, 0, 0, 0.25)
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root._internalUpdate = true
                            const next = Qt.rgba(swatch.r, swatch.g, swatch.b, root.showAlpha && root._alpha > 0.05 ? root._alpha : 1.0)
                            root.selectedColor = next
                            root.syncFromColor(next)
                            root.colorSelected(next)
                            root._internalUpdate = false
                        }
                    }
                }
            }
        }

        // 2D Saturation / Value plane
        Rectangle {
            id: svPlane
            Layout.fillWidth: true
            Layout.preferredHeight: 118
            radius: 8
            clip: true
            color: Qt.hsva(root._hue, 1, 1, 1)
            border.width: 1
            border.color: root._fieldBorder

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#FFFFFF" }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 1.0; color: "#000000" }
                }
            }

            Rectangle {
                x: root.clamp01(root._sat) * parent.width - width / 2
                y: (1 - root.clamp01(root._val)) * parent.height - height / 2
                width: 14
                height: 14
                radius: 7
                color: "transparent"
                border.width: 2
                border.color: "#FFFFFF"
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: width / 2
                    color: Qt.hsva(root._hue, root._sat, root._val, 1)
                    border.width: 1
                    border.color: Qt.rgba(0, 0, 0, 0.45)
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.CrossCursor
                function updateFromPointer(mx, my) {
                    const s = root.clamp01(mx / Math.max(1, width))
                    const v = root.clamp01(1 - my / Math.max(1, height))
                    root.commitHsva(root._hue, s, v, root._alpha)
                }
                onPressed: mouse => updateFromPointer(mouse.x, mouse.y)
                onPositionChanged: mouse => {
                    if (pressed) updateFromPointer(mouse.x, mouse.y)
                }
            }
        }

        // Hue slider
        ColorRampSlider {
            Layout.fillWidth: true
            implicitHeight: 22
            value: root._hue
            thumbColor: Qt.hsva(root._hue, 1, 1, 1)
            rampColors: ["#FF0000", "#FFFF00", "#00FF00", "#00FFFF", "#0000FF", "#FF00FF", "#FF0000"]
            onPreviewChanged: v => root.commitHsva(v, root._sat, root._val, root._alpha)
            onCommitRequested: v => root.commitHsva(v, root._sat, root._val, root._alpha)
        }

        // Alpha slider
        ColorRampSlider {
            visible: root.showAlpha
            Layout.fillWidth: true
            implicitHeight: 22
            value: root._alpha
            thumbColor: root.selectedColor
            rampColors: [
                Qt.hsva(root._hue, root._sat, root._val, 0.0),
                Qt.hsva(root._hue, root._sat, root._val, 0.17),
                Qt.hsva(root._hue, root._sat, root._val, 0.33),
                Qt.hsva(root._hue, root._sat, root._val, 0.50),
                Qt.hsva(root._hue, root._sat, root._val, 0.67),
                Qt.hsva(root._hue, root._sat, root._val, 0.83),
                Qt.hsva(root._hue, root._sat, root._val, 1.0)
            ]
            onPreviewChanged: v => root.commitHsva(root._hue, root._sat, root._val, v)
            onCommitRequested: v => root.commitHsva(root._hue, root._sat, root._val, v)
        }

        // Preview swatch + Hex input
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                radius: 13
                color: Qt.rgba(0.5, 0.5, 0.5, 0.25)
                border.width: 1
                border.color: root._fieldBorder
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: width / 2
                    color: root.selectedColor
                }
            }

            QQC.TextField {
                id: hexInput
                Layout.fillWidth: true
                implicitHeight: 28
                font.pixelSize: 12
                font.family: "monospace"
                color: root._fg
                selectByMouse: true
                placeholderText: root.showAlpha ? "#AARRGGBB" : "#RRGGBB"
                placeholderTextColor: root._mutedFg
                verticalAlignment: TextInput.AlignVCenter
                leftPadding: 10
                rightPadding: 10
                background: Rectangle {
                    radius: 8
                    color: root._fieldBg
                    border.width: 1
                    border.color: hexInput.activeFocus ? Foundation.AppTheme.accent : root._fieldBorder
                }
                onTextEdited: root.applyHexString(text)
                onAccepted: root.applyHexString(text)
                onEditingFinished: {
                    root.applyHexString(text)
                    text = root.formatHex(root.selectedColor)
                }
            }
        }
    }
}
