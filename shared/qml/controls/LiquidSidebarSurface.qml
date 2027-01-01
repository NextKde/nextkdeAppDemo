import QtQuick
import "../foundation" as Foundation

// Place behind ordinary navigation rows. The host owns the content capture
// and may supply a non-painting Item with a read-only "active" property.
Rectangle {
    id: root
    property LiquidBackdrop backdrop: null
    property color surfaceColor: Foundation.AppTheme.sidebarSurface
    property Component nativeBlur: null
    readonly property bool nativeBlurActive: platform.enabled && platform.item?.active === true
    // Keep the host window clear. Show a solid fallback item only when
    // !nativeTransparencyActive so resizing cannot leave stale opaque regions.
    property bool allowUnblurredTint: false
    readonly property bool nativeTransparencyActive: nativeBlurActive
        || (allowUnblurredTint && platform.enabled && platform.item?.composited === true)
    readonly property bool sampling: optics.sampling
    readonly property real tintStrength: Foundation.AppTheme.dark ? .92 : .90

    readonly property bool _effectsAllowed: visible && enabled && !Foundation.AppTheme.reduceTransparency
        && GraphicsInfo.api !== GraphicsInfo.Software && GraphicsInfo.api !== GraphicsInfo.Unknown
        && GraphicsInfo.api !== GraphicsInfo.Null
    // Compensate for the sampled tint so empty pixels keep the same alpha
    // as content starts moving under the sidebar.
    readonly property real _overlayAlpha: sampling ? optics.opacity * tintStrength : 0
    clip: nativeTransparencyActive
    color: nativeTransparencyActive
        ? Foundation.AppTheme.withAlpha(surfaceColor, (tintStrength - _overlayAlpha) / (1 - _overlayAlpha))
        : Foundation.AppTheme.opaque(surfaceColor)

    Loader {
        id: platform
        anchors.fill: parent
        sourceComponent: root.nativeBlur
        // Invalid or idle content affects only the same-window optics.
        enabled: root._effectsAllowed
    }

    LiquidSurface {
        id: optics
        anchors.fill: parent
        // Clip the antialiased perimeter at a translucent window edge.
        anchors.margins: root.nativeTransparencyActive ? -1 : 0
        radius: 0
        backdrop: root._effectsAllowed ? root.backdrop : null
        visible: sampling
        opacity: .95
        tintColor: Foundation.AppTheme.opaque(root.surfaceColor)
        tintStrength: root.tintStrength
        blurStrength: .25; diffuseStrength: 0; readability: 0
        refractionStrength: .8; edgeWidth: 10; magnification: 1
        reflectionStrength: 0; edgeShadeStrength: 0; rimColor: "transparent"
    }
}
