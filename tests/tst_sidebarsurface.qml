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
    Component {
        id: noBlur
        Item {
            readonly property bool active: false
            readonly property bool composited: enabled && visible
        }
    }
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
            surface.ambientColor = false
            surface.wallpaperColors = []
            surface.nativeBlur = null
            surface.allowUnblurredTint = false
            surface.visible = true
            surface.enabled = true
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
            // Losing one optional source must not blank the other one.
            verify(surface.nativeBlurActive && surface.nativeTransparencyActive)
            fuzzyCompare(surface.color.a, .92, .001)
            capture.active = true
            tryCompare(surface, "sampling", true)
            surface.backdrop = null
            tryCompare(surface, "sampling", false)
            fuzzyCompare(surface.color.a, .92, .001)
        }
        function test_translucencyNeedsBothOptInAndCompositor() {
            Ui.AppTheme.appearanceMode = "light"
            surface.allowUnblurredTint = true
            verify(!surface.nativeTransparencyActive)
            compare(surface.color.a, 1)
            surface.allowUnblurredTint = false
            surface.nativeBlur = noBlur
            verify(!surface.nativeBlurActive && !surface.nativeTransparencyActive)
            compare(surface.color.a, 1)
            surface.allowUnblurredTint = true
            const api = surface.GraphicsInfo.api
            if (api === GraphicsInfo.Software || api === GraphicsInfo.Unknown || api === GraphicsInfo.Null) {
                verify(!surface.nativeTransparencyActive)
                compare(surface.color.a, 1)
                return
            }
            tryCompare(surface, "nativeTransparencyActive", true)
            verify(!surface.nativeBlurActive)
            fuzzyCompare(surface.color.a, .90, .001)
            capture.active = false
            surface.backdrop = capture
            verify(!surface.sampling && surface.nativeTransparencyActive)
            fuzzyCompare(surface.color.a, .90, .001)
            Ui.AppTheme.appearanceMode = "dark"
            fuzzyCompare(surface.color.a, .92, .001)
            Ui.AppTheme.reduceTransparency = true
            verify(!surface.nativeTransparencyActive)
            compare(surface.color.a, 1)
            Ui.AppTheme.reduceTransparency = false
            tryCompare(surface, "nativeTransparencyActive", true)
            surface.enabled = false
            verify(!surface.nativeTransparencyActive)
            compare(surface.color.a, 1)
            surface.enabled = true
            surface.visible = false
            verify(!surface.nativeTransparencyActive)
            compare(surface.color.a, 1)
        }
        function test_ambientColor() {
            surface.ambientColor = true
            surface.allowUnblurredTint = true
            surface.nativeBlur = noBlur
            verify(!surface.nativeTransparencyActive)
            compare(surface.color.a, 1)
            surface.backdrop = capture
            const api = surface.GraphicsInfo.api
            if (api === GraphicsInfo.Software || api === GraphicsInfo.Unknown || api === GraphicsInfo.Null) {
                verify(!surface.sampling)
                return
            }
            tryCompare(surface, "sampling", true)
            compare(surface.color.a, 1)
            // The compositor may withdraw blur without warning. A changing
            // capability must never expose unfiltered pixels in this mode.
            surface.nativeBlur = marker
            verify(!surface.nativeBlurActive && !surface.nativeTransparencyActive)
            compare(surface.color.a, 1)
            capture.active = false
            tryCompare(surface, "sampling", false)
            verify(!surface.nativeTransparencyActive)
            compare(surface.color.a, 1)
            Ui.AppTheme.appearanceMode = "dark"
            capture.active = true
            tryCompare(surface, "sampling", true)
            surface.nativeBlur = null
            surface.nativeBlur = marker
            verify(!surface.nativeTransparencyActive)
            fuzzyCompare(surface.tintStrength, .92, .001)
            compare(surface.color.a, 1)
            Ui.AppTheme.reduceTransparency = true
            verify(!surface.nativeTransparencyActive && !surface.sampling)
            compare(surface.color.a, 1)
        }
        function test_wallpaperMetadata() {
            Ui.AppTheme.appearanceMode = "light"
            surface.wallpaperColors = [Qt.rgba(1, 0, 0, 1), Qt.rgba(0, 0, 1, 1)]
            verify(!surface.wallpaperActive)
            surface.ambientColor = true
            const api = surface.GraphicsInfo.api
            const accelerated = api !== GraphicsInfo.Software && api !== GraphicsInfo.Null && api !== GraphicsInfo.Unknown
            tryCompare(surface, "wallpaperActive", accelerated)
            compare(surface.color.a, 1)
            verify(!surface.sampling && !surface.nativeTransparencyActive)
            surface.backdrop = capture
            tryCompare(surface, "sampling", accelerated)
            verify(!surface.wallpaperActive)
            surface.backdrop = null
            tryCompare(surface, "wallpaperActive", accelerated)
            Ui.AppTheme.appearanceMode = "dark"
            fuzzyCompare(surface.tintStrength, .92, .001)
            Ui.AppTheme.reduceTransparency = true
            verify(!surface.wallpaperActive)
            Ui.AppTheme.reduceTransparency = false
            surface.enabled = false
            verify(!surface.wallpaperActive)
            surface.enabled = true
            surface.visible = false
            verify(!surface.wallpaperActive)
            surface.visible = true
            tryCompare(surface, "wallpaperActive", accelerated)
            for (const unsuitable of [["red", "transparent"], ["red"], ["red", "blue", "yellow"], []]) {
                surface.wallpaperColors = unsuitable
                verify(!surface.wallpaperActive)
                compare(surface.color.a, 1)
            }
        }
        function test_wallpaperSwap() {
            Ui.AppTheme.appearanceMode = "light"
            surface.ambientColor = true
            surface.wallpaperColors = ["#f92612", "#e8295e"]
            const api = surface.GraphicsInfo.api
            if (api === GraphicsInfo.Software || api === GraphicsInfo.Unknown || api === GraphicsInfo.Null) {
                verify(!surface.wallpaperActive)
                return
            }
            tryCompare(surface, "wallpaperActive", true)
            function top() { return grabImage(surface).pixel(95, 32) }
            function warm() { const c = top(); return c.r > .25 && c.a === 1 }
            function cool() { const c = top(); return c.r < .19 && c.b > .44 && c.a === 1 }
            tryVerify(warm)
            surface.wallpaperColors = ["#0057f1", "#007ecd"]
            tryVerify(cool)
            surface.wallpaperColors = []
            tryCompare(surface, "wallpaperActive", false)
            surface.wallpaperColors = ["#f92612", "#e8295e"]
            tryVerify(warm)
            Ui.AppTheme.reduceTransparency = true
            tryVerify(function() { return Math.abs(top().r - .2) < .01 })
            Ui.AppTheme.reduceTransparency = false
            tryVerify(warm)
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
