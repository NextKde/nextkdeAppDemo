import QtQuick
import QtQuick.Controls
import QtQuick.Window
import "../foundation" as Foundation

// 液态/实色通用操作按钮 —— 按钮规则的唯一权威来源（Gallery 按钮页只做演示）。
//
// 用法按四步取值，顺序固定：
//   1) 材质  ：默认液态（悬浮在内容之上、采样背景折射）。
//              嵌在内容之内的按钮设 materialForm: true 切换实色。
//   2) 大小  ：工具栏设 toolbarAction: true，尺寸跟随 LiquidStyle；其他位置设 implicitHeight——
//              正文文字旁行内按钮暂用 20 / 普通非液态 Dialog 底栏 24 /
//              工具栏 28（图标按钮）/ 内容区独立操作 28 /
//              液态 Dialog 的实色底部按钮 30 / 浮层 28。
//   3) 圆角  ：液态恒为胶囊，不要设置 cornerRadius。
//              实色 28、30 也是胶囊；实色 26、24、20、18 必须显式 cornerRadius: 6。
//              这是唯一允许覆盖 cornerRadius 的场景。
//   4) 颜色  ：一般不指定，组件按 AppTheme 自动取值——
//              highlighted/checked → accent 底白字；浅色普通实色 → 纯黑字；
//              浅色液态 → 较浅的深灰字；
//              destructive → 红字（底不变）；disabled → 淡字（底不变）。
//              覆盖 textColor/accentColor/surfaceColor 仅用于特殊场景，需在调用处注释原因。
//
// 常用属性：
//   toolbarAction 工具栏规格：共享高度与图标大小；配合 iconOnly 使用方形按钮
//   materialForm  实色开关（见上）
//   secondary     次级样式（弱化底色）
//   destructive   危险操作（红字）
//   cornerRadius  圆角，默认胶囊；仅"实色+小尺寸"允许 6
//   iconOnly + iconName/iconFilled/iconSize  纯图标按钮（内容居中，无文字内边距）
//   adaptiveGlass / convexLens             透镜光学开关（默认凸面透镜）
Button {
    id: root
    property string liquidIntensity: LiquidStyle.intensityLevel
    readonly property var _intensity: LiquidStyle.intensityProfile(liquidIntensity)
    property LiquidBackdrop backdrop: LiquidStyle.backdropForItem(root, root.Window.window)
    property bool materialForm: ControlForm.materialForm
    property bool darkAppearance: Foundation.AppTheme.dark
    property bool reduceMotion: Foundation.AppTheme.reduceMotion
    property bool secondary: false
    property bool destructive: false
    // Compact glyph actions keep their content centered without label insets.
    property bool shadowEnabled: false
    property int shadowLevel: LiquidStyle.shadowLevel
    property real shadowOpacity: LiquidStyle.shadowProfile(shadowLevel).opacity
    property bool adaptiveGlass: false
    property bool convexLens: !adaptiveGlass
    // 液态按钮恒为药丸；仅实色紧凑按钮使用 6px 小圆角
    property real cornerRadius: stacked ? height / 2 : !materialForm ? height / 2
        : (Foundation.AppTheme.compactDesign && height < 28 ? 6 : height / 2)
    property bool iconOnly: false
    property bool hasMenu: false
    readonly property real _menuChevronSize: 10
    readonly property real _menuChevronSpacing: root.iconName.length ? 2 : 4
    property bool toolbarAction: false
    property bool stacked: false          // 图标在上、文字在下
    property string stackedText: ""
    property real stackedIconSize: 14
    property real stackedTextSize: 10
    property string iconName: ""
    property bool iconFilled: false
    property real iconSize: toolbarAction ? LiquidStyle.toolbarIconSize : 16
    // 主操作（highlighted/checked）在强调色底上用白字，符合 macOS 惯例
    property color textColor: !enabled ? Foundation.AppTheme.disabledText
        : destructive ? Foundation.AppTheme.destructive
        : (highlighted || checked) ? "#FFFFFF"
        : root.materialForm
            ? (root.darkAppearance ? Foundation.AppTheme.text : "#000000")
            : (root.darkAppearance ? "#D6D6DA" : "#55555A")
    property color iconColor: textColor
    property color surfaceColor: Foundation.AppTheme.compactDesign ? Foundation.AppTheme.controlBackground
        : root.darkAppearance ? "#20252f" : "#ffffff"
    property real fillOpacity: LiquidStyle.controlFillOpacity
    property color accentColor: Foundation.AppTheme.accent
    property color focusRingColor: Foundation.AppTheme.focusRing
    property bool keyboardFocusOnly: false
    readonly property bool sampling: !materialForm && buttonGlass.sampling
    readonly property real opticalExpansion: buttonGlass.scale
    readonly property real opticalRefraction: buttonGlass.refractionStrength
    readonly property real opticalMagnification: buttonGlass.magnification
    readonly property real opticalReflection: buttonGlass.reflectionStrength
    hoverEnabled: true
    implicitHeight: stacked ? 38 : (toolbarAction || !materialForm) ? LiquidStyle.toolbarButtonHeight
        : Foundation.AppTheme.compactDesign ? 28 : 36
    font.weight: Font.Medium
    Binding {
        target: root; property: "font.pixelSize"
        value: Foundation.AppTheme.compactControlFontSize; when: Foundation.AppTheme.compactDesign
        restoreMode: Binding.RestoreBindingOrValue
    }
    Binding {
        target: root; property: "topPadding"
        value: root.stacked ? 0 : 4; when: Foundation.AppTheme.compactDesign
        restoreMode: Binding.RestoreBindingOrValue
    }
    Binding {
        target: root; property: "bottomPadding"
        value: root.stacked ? 0 : 4; when: Foundation.AppTheme.compactDesign
        restoreMode: Binding.RestoreBindingOrValue
    }
    implicitWidth: stacked ? Math.max(56, stackedTextItem.implicitWidth + 22)
        : iconOnly ? (hasMenu ? implicitHeight + 10 : implicitHeight)
        : Math.max(toolbarAction ? 2 * LiquidStyle.toolbarButtonHeight : 76,
            contentItem.implicitWidth + leftPadding + rightPadding)
    leftPadding: stacked ? 0 : iconOnly ? 0 : Foundation.AppTheme.compactDesign ? 12 : 14
    rightPadding: stacked ? 0 : iconOnly ? 0 : Foundation.AppTheme.compactDesign ? 12 : 14
    scale: Foundation.AppTheme.compactDesign || adaptiveGlass ? 1 : materialForm ? (down ? .98 : 1) : hovered ? 1.03 : 1
    Behavior on scale { NumberAnimation { duration: root.reduceMotion ? 0 : Foundation.AppTheme.motionFast; easing.type: Easing.OutCubic } }
    // 禁用靠文字色表达，不整块降透明度
    opacity: 1
    contentItem: Item {
        id: buttonContent
        readonly property real chevronExtra: root.hasMenu ? (root._menuChevronSpacing + root._menuChevronSize) : 0
        implicitWidth: (root.iconName.length ? root.iconSize : caption.implicitWidth) + chevronExtra
        implicitHeight: Math.max(caption.implicitHeight, root.iconName.length ? root.iconSize : 0, root.hasMenu ? root._menuChevronSize : 0)
        Row {
            anchors.centerIn: parent
            spacing: root._menuChevronSpacing
            Label {
                id: caption
                anchors.verticalCenter: parent.verticalCenter
                visible: !root.iconName.length
                width: visible ? Math.min(implicitWidth, Math.max(0, buttonContent.width - buttonContent.chevronExtra)) : 0
                text: root.text
                font: root.font
                color: root.textColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: root.iconOnly ? Text.ElideNone : Text.ElideRight
                renderType: Foundation.AppTheme.textRenderType(caption)
            }
            VectorIcon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.iconName.length > 0
                filled: root.iconFilled
                name: root.iconName
                size: root.iconSize
                color: root.iconColor
            }
            VectorIcon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.hasMenu
                name: "chevron_down"
                size: root._menuChevronSize
                color: root.iconName.length > 0 ? root.iconColor : root.textColor
                opacity: root.enabled ? 0.72 : 1
            }
        }
    }
    property Item _stackedContent: Item {
        visible: root.stacked
        implicitWidth: stackedColumn.implicitWidth
        implicitHeight: stackedColumn.implicitHeight
        Column {
            id: stackedColumn
            anchors.centerIn: parent
            spacing: 0
            topPadding: 7
            bottomPadding: 7
            VectorIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: root.iconName
                size: root.stackedIconSize
                color: root.iconColor
            }
            Text {
                id: stackedTextItem
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.stackedText
                color: root.iconColor
                font.pixelSize: root.stackedTextSize
                height: root.stackedTextSize
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideNone
            }
        }
    }
    Binding {
        target: root; property: "contentItem"
        value: root._stackedContent; when: root.stacked
        restoreMode: Binding.RestoreBindingOrValue
    }
    background: Item {
        // Independent sibling behind the glass, never part of its material.
        LiquidOuterShadow {
            anchors.fill: parent
            z: -1
            radius: buttonGlass.radius
            outwardOffset: LiquidStyle.controlShadowOutset
            shadowLevel: root.shadowLevel
            visible: !root.materialForm && root.shadowEnabled
            shadowOpacity: root.shadowOpacity
        }
        Rectangle {
            anchors.fill: parent
            // 主操作与实色档都走实底：强调色要真蓝，不能被液态层洗淡
            visible: root.materialForm || root.highlighted || root.checked
            radius: root.cornerRadius
            color: root.highlighted || root.checked ? root.accentColor
                : root.flat && !root.hovered && !root.down ? "transparent" : root.surfaceColor
            Rectangle {
                anchors.fill: parent; radius: parent.radius
                color: Foundation.AppTheme.text
                opacity: root.down ? .13 : root.hovered ? .07 : 0
            }
        }
        LiquidSurface {
        id: buttonGlass
        anchors.fill: parent
        visible: !root.materialForm && !root.highlighted && !root.checked
        darkAppearance: root.darkAppearance
        adaptiveGlass: root.adaptiveGlass
        convexLens: root.convexLens
        edgeShadeStrength: 0
        fullHighlight: !root.adaptiveGlass
        gradientFill: !root.adaptiveGlass
        fillCenterExtent: LiquidStyle.controlFillCenterExtent
        fillWhiteRimX: LiquidStyle.controlFillWhiteRimX
        fillWhiteRimY: root.darkAppearance ? 0 : LiquidStyle.controlFillWhiteRimY
        fillEdgeSpanY: root.darkAppearance ? LiquidStyle.controlFillEdgeSpanDark : -1
        fillEdgeColor: root.highlighted || root.checked ? root.accentColor : root.darkAppearance ? LiquidStyle.controlFillEdgeDark : LiquidStyle.controlFillEdge
        whiteEdgeDepth: 0
        whiteEdgeAlpha: 0
        // Preserve the actual sampled texture; the bezel supplies depth.
        blurStrength: root.convexLens ? root._intensity.blur : .45
        readability: 0
        edgeWidth: Math.min(10, height * .28)
        refractionStrength: root.adaptiveGlass ? .6 : root.hovered ? root._intensity.hoverRefraction : root._intensity.refraction
        magnification: root.adaptiveGlass ? 1 : root.hovered ? root._intensity.hoverMagnification : root._intensity.magnification
        Behavior on refractionStrength { NumberAnimation { duration: root.reduceMotion ? 0 : Foundation.AppTheme.motionFast } }
        Behavior on magnification { NumberAnimation { duration: root.reduceMotion ? 0 : Foundation.AppTheme.motionFast } }
        radius: root.cornerRadius
        backdrop: root.materialForm ? null : root.backdrop
        reflectionStrength: root.adaptiveGlass ? .12 : root.hovered ? root._intensity.hoverReflection : root._intensity.reflection
        Behavior on reflectionStrength { NumberAnimation { duration: root.reduceMotion ? 0 : Foundation.AppTheme.motionFast } }
        tintColor: root.highlighted || root.checked ? root.accentColor : root.darkAppearance ? LiquidStyle.controlFillCenterDark : LiquidStyle.controlFillCenter
        tintStrength: root.highlighted || root.checked ? 0.24 : root.fillOpacity
        Behavior on tintStrength {
            NumberAnimation { duration: root.reduceMotion ? 0 : Foundation.AppTheme.motionFast }
        }
        opacity: root.flat && !root.hovered && !root.checked && !root.visualFocus ? 0.45 : 1
        }
        Rectangle {
            anchors.fill: parent
            visible: !root.materialForm && root.adaptiveGlass
            radius: root.cornerRadius
            color: root.checked ? root.accentColor : Foundation.AppTheme.text
            opacity: root.down ? .10 : root.hovered ? .06 : root.checked ? .13 : 0
            Behavior on opacity { NumberAnimation { duration: root.reduceMotion ? 0 : 150 } }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            radius: root.cornerRadius + 2
            color: "transparent"
            border.width: 2
            border.color: root.focusRingColor
            visible: root.materialForm && root.visualFocus
        }
    }
}
