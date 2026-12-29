import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../Kos/Ui/foundation" as Ui
import "../../Kos/Ui/controls" as Controls

RowLayout {
    id: example
    property string language: "en"
    property int currentIndex: 0
    readonly property var destinations: language === "zh"
        ? ["资料库", "个人收藏", "下载"] : ["Library", "Favorites", "Downloads"]
    spacing: 0

    Ui.KosSidebar {
        floating: false
        surfaceColor: "transparent"
        expandedWidth: 180
        Controls.LiquidSidebarSurface {
            id: surface
            anchors.fill: parent
            backdrop: Controls.LiquidStyle.backdropForItem(surface, surface.Window.window)
        }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 3
            Repeater {
                model: example.destinations
                delegate: Controls.LiquidNavigationButton {
                    required property int index
                    required property string modelData
                    Layout.fillWidth: true
                    specificationForm: true
                    text: modelData
                    checked: example.currentIndex === index
                    onClicked: example.currentIndex = index
                }
            }
            Item { Layout.fillHeight: true }
        }
    }
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        color: Ui.AppTheme.contentBackground
        Column {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: 18
            spacing: 8
            Label {
                text: example.destinations[example.currentIndex]
                color: Ui.AppTheme.text
                font.pixelSize: 20
                font.weight: Font.DemiBold
            }
            Label {
                text: surface.sampling
                    ? (example.language === "zh" ? "应用内采样" : "In-window sampling")
                        + " · " + Math.round(surface.tintStrength * 100) + "%"
                    : (example.language === "zh" ? "纯色背景" : "Solid background")
                color: Ui.AppTheme.mutedText
            }
        }
    }
}
