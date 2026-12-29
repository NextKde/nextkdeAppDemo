import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../Kos/Ui/foundation" as Ui
import "../Kos/Ui/controls" as Controls
import "ComponentCatalog.mjs" as Catalog
import "components"

ScrollView {
    id: page
    required property var entry
    property real toolbarScrollInset: 0
    readonly property real scrollOffset: contentItem && contentItem.contentY !== undefined
        ? Math.max(0, contentItem.contentY - (contentItem.originY || 0)) : 0
    property string language: "en"
    property string backgroundMode: "gradient"
    property string exampleCode: ""
    property string sourceError: ""
    property bool demoEnabled: true
    readonly property bool isButtonPage: entry !== null && entry.id === "button"
    readonly property bool isRulesOnlyPage: entry !== null
        && (entry.id === "button" || entry.id === "text-field" || entry.id === "combo-box")
    readonly property int contentIndent: tokens.pageInset
    readonly property int exampleSection: whitePanel.visible ? 2 : 1
    readonly property int apiSection: exampleSection + 1

    MaterialSpecTokens { id: tokens; dark: Ui.AppTheme.dark }

    function tr(en, zh) { return language === "zh" ? zh : en }
    function resetExample() {
        preview.active = false
        preview.active = !page.isRulesOnlyPage
        whitePreview.active = false
        whitePreview.active = Qt.binding(function() { return whitePanel.visible })
    }

    clip: true
    contentWidth: availableWidth
    onEntryChanged: {
        exampleCode = ""
        sourceError = ""
        demoEnabled = true
        if (contentItem) contentItem.contentY = contentItem.originY || 0
    }

    property FileView exampleSource: FileView {
        path: page.entry ? Quickshell.shellDir + "/gallery/examples/" + page.entry.example : ""
        preload: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            // The source-tree import maps to the same Kos.Ui types linked by applications.
            page.exampleCode = text()
                .replace('import "../../Kos/Ui/foundation" as Ui', 'import Kos.Ui as Ui')
                .replace('import "../../Kos/Ui/controls" as Controls', 'import Kos.Ui as Controls')
            page.sourceError = ""
        }
        onLoadFailed: page.sourceError = page.tr("Could not read the example source.", "无法读取示例源码。")
    }

    ColumnLayout {
        width: page.availableWidth
        Item { visible: page.toolbarScrollInset > 0; Layout.fillWidth: true; Layout.preferredHeight: Math.max(0, page.toolbarScrollInset - parent.spacing) }
        spacing: tokens.sectionGap

        Label {
            Layout.fillWidth: true
            text: page.entry ? Catalog.summary(page.entry, page.language) : ""
            color: Ui.AppTheme.withAlpha(Ui.AppTheme.text, 0.82)
            wrapMode: Text.WordWrap
        }
        Label {
            text: page.entry ? page.entry.type : ""
            color: Ui.AppTheme.text
            font.family: "monospace"
        }

        RowLayout {
            Layout.fillWidth: true
            Label {
                visible: page.isRulesOnlyPage
                Layout.fillWidth: true
                text: page.tr("01.Overview", "01.总览")
                color: tokens.labelPrimary
                font.pixelSize: 24
                font.weight: Font.Bold
            }
            Label {
                visible: !page.isRulesOnlyPage
                Layout.fillWidth: true
                text: page.tr("Interactive example", "交互示例")
                color: Ui.AppTheme.text
                font.weight: Font.DemiBold
            }
            Label { text: page.tr("Enabled", "启用"); color: Ui.AppTheme.withAlpha(Ui.AppTheme.text, 0.82) }
            Switch {
                checked: page.demoEnabled
                Accessible.name: page.tr("Enable example", "启用示例")
                onToggled: page.demoEnabled = checked
            }
            Controls.LiquidActionButton {
                materialForm: true
                scale: 1
                cornerRadius: tokens.controlRadius
                focusRingColor: tokens.focusAccent
                surfaceColor: tokens.plainFill
                Layout.preferredHeight: tokens.controlHeight
                font.pixelSize: tokens.searchFontSize
                text: page.tr("Reset", "重置")
                onClicked: page.resetExample()
            }
        }


        Label {
            visible: whitePanel.visible && !page.isRulesOnlyPage
            text: page.tr("01 · Component examples", "01 · 组件分类示例")
            color: Ui.AppTheme.text
            font.pixelSize: tokens.sectionTitleSize; font.weight: Font.DemiBold
            topPadding: tokens.sectionPadding; bottomPadding: tokens.sectionPadding
        }

        // Unbacked and selected-background control groups are sibling previews.
        Pane {
            id: whitePanel
            Layout.fillWidth: true
            visible: page.entry !== null && ["button", "text-field", "combo-box", "segmented", "bottom-navigation", "navigation"].indexOf(page.entry.id) >= 0
            padding: page.contentIndent
            implicitHeight: whitePreview.item ? whitePreview.item.implicitHeight + padding * 2 : 0
            background: Item {}
            contentItem: Loader {
                id: whitePreview
                active: whitePanel.visible
                enabled: page.demoEnabled
                onLoaded: {
                    if (item && "language" in item)
                        item.language = Qt.binding(function() { return page.language })
                    if (item && "sectionPrefix" in item) item.sectionPrefix = "01"
                }
                source: whitePanel.visible ? Qt.resolvedUrl("examples/" + page.entry.example
                    + "?revision=unbacked-controls-6") : ""
            }
        }

        // Rules pages end after their primary examples. Other components keep
        // their backdrop preview, API reference and source sections.
        Label {
            Layout.topMargin: tokens.sectionGap
            visible: !page.isRulesOnlyPage
            text: ("0" + page.exampleSection) + " · " + (whitePanel.visible
                ? page.tr("Background comparison", "背景对照") : page.tr("Interactive examples", "交互示例"))
            color: Ui.AppTheme.text
            font.pixelSize: tokens.sectionTitleSize; font.weight: Font.DemiBold
            topPadding: tokens.sectionPadding; bottomPadding: tokens.sectionPadding
        }
        Pane {
            Layout.fillWidth: true
            visible: !page.isRulesOnlyPage
            padding: previewBackdrop.isSidebar ? 0 : page.contentIndent
            clip: true
            implicitHeight: previewHost.implicitHeight + padding * 2
            background: GalleryBackdrop {
                id: previewScene
                mode: page.entry && ["settings", "tooltip"].indexOf(page.entry.id) >= 0 ? "ordinary" : page.backgroundMode
                visible: !page.entry || page.entry.id !== "liquid-number"
            }
            readonly property alias contentBackdrop: previewBackdrop
            Controls.LiquidBackdrop {
                id: previewBackdrop
                sourceItem: previewScene
                readonly property bool isSidebar: page.entry?.id === "sidebar-surface"
                resolutionScale: isSidebar ? .5 : 1
                maximumTextureSize: isSidebar ? 1024 : 2048
                blur: isSidebar && available && !Ui.AppTheme.reduceTransparency ? .45 : 0
                registerAsDefault: false
                active: page.backgroundMode !== "desktop" && (!isSidebar
                    || (page.visible && !Ui.AppTheme.reduceTransparency && GraphicsInfo.api !== GraphicsInfo.Software))
            }
            contentItem: Item {
                id: previewHost
                implicitHeight: preview.item ? Math.max(160, preview.item.implicitHeight) : 160

                Loader {
                    id: preview
                    active: !page.isRulesOnlyPage
                    anchors.fill: parent
                    enabled: page.demoEnabled
                    onLoaded: {
                        if (item && "language" in item)
                            item.language = Qt.binding(function() { return page.language })
                        if (item && "sectionPrefix" in item)
                            item.sectionPrefix = Qt.binding(function() { return "0" + page.exampleSection })
                    }
                    // Use a new URL for the reorganized examples so the live
                    // QQmlEngine cannot reuse their previous compiled component.
                    source: active && page.entry ? Qt.resolvedUrl("examples/" + page.entry.example
                        + ((page.entry.id === "button" || page.entry.id === "text-field" || page.entry.id === "switch")
                            ? "?revision=switch-jelly-7" : "")) : ""
                }

                Label {
                    anchors.centerIn: parent
                    width: parent.width
                    visible: preview.status === Loader.Error
                    text: page.tr("Example unavailable. Check its runtime dependencies.", "示例无法加载，请检查所需的运行环境。")
                    color: Ui.AppTheme.destructive
                    wrapMode: Text.WordWrap
                }
            }
        }

        Label {
            Layout.topMargin: tokens.sectionGap
            visible: !page.isRulesOnlyPage
            text: "0" + page.apiSection + " · " + page.tr("API reference", "接口说明")
            color: Ui.AppTheme.text
            font.pixelSize: tokens.sectionTitleSize
            font.weight: Font.DemiBold
            topPadding: tokens.sectionPadding
            bottomPadding: tokens.sectionPadding
        }
        Repeater {
            model: page.entry ? page.entry.api : []
            delegate: ColumnLayout {
                required property var modelData
                required property int index
                visible: !page.isRulesOnlyPage
                Layout.fillWidth: true
                Layout.topMargin: 8
                Layout.bottomMargin: tokens.sectionGap
                Layout.leftMargin: page.contentIndent
                Layout.rightMargin: page.contentIndent
                spacing: 8
                Label {
                    Layout.fillWidth: true
                    text: "0" + page.apiSection + "." + (index + 1) + " · " + modelData[0]
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                    font.family: "monospace"
                    color: Ui.AppTheme.text
                    wrapMode: Text.WrapAnywhere
                }
                Label {
                    Layout.fillWidth: true
                    text: modelData[page.language === "zh" ? 2 : 1]
                    color: Ui.AppTheme.withAlpha(Ui.AppTheme.text, 0.82)
                    wrapMode: Text.WordWrap
                }
            }
        }

        Label {
            Layout.fillWidth: true
            visible: !page.isRulesOnlyPage
            text: "0" + (page.apiSection + 1) + " · " + page.tr("Code example", "代码示例")
            color: Ui.AppTheme.text
            font.pixelSize: tokens.sectionTitleSize; font.weight: Font.DemiBold
            topPadding: tokens.sectionPadding; bottomPadding: tokens.sectionPadding
        }
        CodeBlock {
            visible: !page.isRulesOnlyPage
            Layout.fillWidth: true
            Layout.leftMargin: page.contentIndent
            Layout.rightMargin: page.contentIndent
            code: page.exampleCode; language: page.language
        }
        Label {
            visible: !page.isRulesOnlyPage && page.sourceError.length > 0
            text: page.sourceError
            color: Ui.AppTheme.destructive
        }
        Label {
            visible: !page.isRulesOnlyPage
            Layout.fillWidth: true
            Layout.leftMargin: page.contentIndent
            Layout.rightMargin: page.contentIndent
            text: page.entry ? page.entry.source : ""
            color: Ui.AppTheme.withAlpha(Ui.AppTheme.text, 0.82)
            font.family: "monospace"
            wrapMode: Text.WrapAnywhere
        }
        Controls.LiquidActionButton {
            visible: !page.isRulesOnlyPage
            materialForm: true
            scale: 1
            cornerRadius: tokens.controlRadius
            focusRingColor: tokens.focusAccent
            surfaceColor: tokens.plainFill
            Layout.preferredHeight: tokens.controlHeight
            font.pixelSize: tokens.searchFontSize
            Layout.leftMargin: page.contentIndent
            text: page.tr("Open component source", "查看组件源码")
            onClicked: Qt.openUrlExternally("file://" + Quickshell.shellDir + "/../" + page.entry.source)
        }
        Item { Layout.preferredHeight: 12 }
    }
}
