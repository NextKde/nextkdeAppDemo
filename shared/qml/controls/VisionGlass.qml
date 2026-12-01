import QtQuick
import QtQuick.Window
import QtQuick.Effects
import "../foundation" as Foundation

// Pure-QML visionOS-inspired frosted glass surface with neutral smoked tint,
// vibrancy-boosted backdrop blur, top sheen, and diagonal specular rim.
Item {
    id: root

    property Item sourceItem: null
    property real radius: height / 2
    property bool darkAppearance: Foundation.AppTheme.relativeLuminance(Foundation.AppTheme.contentSecondaryBackground) < 0.28
    property bool reduceTransparency: false
    property bool shadowEnabled: true

    readonly property real effectiveRadius: Math.max(1, Math.min(radius, width / 2, height / 2))
    readonly property bool canSample: !reduceTransparency
        && visible
        && sourceItem !== null
        && sourceItem.width > 0
        && sourceItem.height > 0
        && GraphicsInfo.api !== GraphicsInfo.Software
        && width > 0
        && height > 0

    property real sampleX: 0
    property real sampleY: 0
    readonly property real blurPad: 32

    function updateMapping() {
        if (!canSample) {
            return
        }
        const pt = mapToItem(sourceItem, 0, 0)
        if (Number.isFinite(pt.x) && Number.isFinite(pt.y)) {
            sampleX = pt.x
            sampleY = pt.y
        }
    }

    Component.onCompleted: Qt.callLater(updateMapping)
    onCanSampleChanged: Qt.callLater(updateMapping)
    onSourceItemChanged: Qt.callLater(updateMapping)
    onVisibleChanged: if (visible) Qt.callLater(updateMapping)
    onWidthChanged: updateMapping()
    onHeightChanged: updateMapping()

    Connections {
        target: root.Window.window
        enabled: root.canSample
        function onAfterAnimating() {
            root.updateMapping()
        }
    }

    // 1. Outer ambient shadow
    LiquidOuterShadow {
        anchors.fill: parent
        visible: root.shadowEnabled
        radius: root.effectiveRadius
        shadowColor: "#000000"
        shadowOpacity: 0.36
        softness: 28
        spread: 28
        offset: Qt.vector2d(0, 8)
    }

    // 2. Blurred + vibrancy-boosted background, adaptive tint, and top sheen
    Rectangle {
        id: pillMask
        width: root.width
        height: root.height
        radius: root.effectiveRadius
        color: "white"
        visible: false
        layer.enabled: true
    }

    Item {
        id: glassBody
        anchors.fill: parent
        visible: root.canSample
        layer.enabled: root.canSample
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: pillMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        ShaderEffectSource {
            x: -root.blurPad
            y: -root.blurPad
            width: parent.width + root.blurPad * 2
            height: parent.height + root.blurPad * 2
            sourceItem: root.sourceItem
            live: true
            sourceRect: Qt.rect(root.sampleX - root.blurPad,
                                root.sampleY - root.blurPad,
                                width,
                                height)
            layer.enabled: root.canSample
            layer.effect: MultiEffect {
                blurEnabled: true
                blur: 1.0
                blurMax: 64
                saturation: 0.45
                brightness: -0.02
            }
        }

        // Neutral smoked translucent glass tint
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(24 / 255, 26 / 255, 32 / 255, 0.38)
        }

        // Top specular sheen
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Qt.rgba(1, 1, 1, 0.16)
                }
                GradientStop {
                    position: 0.48
                    color: "transparent"
                }
                GradientStop {
                    position: 1.0
                    color: Qt.rgba(0, 0, 0, 0.10)
                }
            }
        }
    }

    // Solid fallback when reduceTransparency or software rendering is active
    Rectangle {
        anchors.fill: parent
        visible: !root.canSample
        radius: root.effectiveRadius
        color: Qt.rgba(30 / 255, 32 / 255, 38 / 255, 0.92)
    }

    // 3. Kos.Ui signature opposing-corner thin specular highlight rim
    ShaderEffect {
        anchors.fill: parent
        visible: GraphicsInfo.api !== GraphicsInfo.Software && width > 0 && height > 0
        vertexShader: Qt.resolvedUrl("shaders/liquid_reflection.vert.qsb")
        fragmentShader: Qt.resolvedUrl("shaders/liquid_diagonal_thin.frag.qsb")
        property vector2d surfaceSize: Qt.vector2d(Math.max(1, root.width), Math.max(1, root.height))
        property real radius: root.effectiveRadius
        property real reflectionStrength: 1.15
        property color rimColor: Qt.rgba(1, 1, 1, 0.30)
    }
}
