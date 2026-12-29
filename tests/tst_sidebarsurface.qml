import QtQuick
import QtTest
import "../demo/Kos/Ui/foundation" as Ui
import "../demo/Kos/Ui/controls" as Controls

Item {
    width: 320
    height: 240
    Rectangle { id: scene; anchors.fill: parent; color: "coral" }
    Controls.LiquidBackdrop { id: capture; sourceItem: scene; registerAsDefault: false }
    Component { id: marker; Item { readonly property bool active: enabled } }
    Controls.LiquidSidebarSurface {
        id: surface
        width: 160
        height: parent.height
        surfaceColor: Qt.rgba(.2, .3, .4, .2)
    }
    TestCase {
        name: "SidebarSurface"
        when: windowShown
        function cleanup() {
            surface.nativeBlur = null
            surface.backdrop = null
            capture.active = true
            Ui.AppTheme.reduceTransparency = false
            Ui.AppTheme.appearanceMode = "system"
        }
        function test_solidDefault() {
            compare(surface.color.a, 1)
            verify(!surface.nativeBlurActive && !surface.sampling)
        }
        function test_optIn() {
            Ui.AppTheme.appearanceMode = "light"
            surface.nativeBlur = marker
            const graphics = surface.GraphicsInfo.api
            if (graphics === GraphicsInfo.Software || graphics === GraphicsInfo.Unknown || graphics === GraphicsInfo.Null) {
                compare(surface.color.a, 1)
                verify(!surface.nativeBlurActive)
                return
            }
            tryCompare(surface, "nativeBlurActive", true)
            fuzzyCompare(surface.color.a, .90, .001)
            Ui.AppTheme.appearanceMode = "dark"
            fuzzyCompare(surface.color.a, .92, .001)
            surface.backdrop = capture
            tryCompare(surface, "sampling", true)
            verify(surface.nativeBlurActive)
            capture.active = false
            tryCompare(surface, "sampling", false)
            verify(!surface.nativeBlurActive)
            compare(surface.color.a, 1)
        }
        function test_reducedAndHidden() {
            surface.nativeBlur = marker
            surface.backdrop = capture
            Ui.AppTheme.reduceTransparency = true
            verify(!surface.nativeBlurActive && !surface.sampling)
            compare(surface.color.a, 1)
            surface.visible = false
            Ui.AppTheme.reduceTransparency = false
            verify(!surface.nativeBlurActive && !surface.sampling)
            surface.visible = true
        }
    }
}
