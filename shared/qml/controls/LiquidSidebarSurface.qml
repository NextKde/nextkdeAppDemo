import QtQuick
import QtQuick.Effects
import "../foundation" as Foundation

// Place behind ordinary navigation rows. The host owns the content capture
// and may supply a non-painting Item with a read-only "active" property.
Rectangle {
    id: root
    property LiquidBackdrop backdrop: null
    property color surfaceColor: Foundation.AppTheme.sidebarSurface
    property Component nativeBlur: null
    readonly property bool nativeBlurActive: platform.active && platform.enabled && platform.item?.active === true
    // Keep the host window clear. Show a solid fallback item only when
    // !nativeTransparencyActive so resizing cannot leave stale opaque regions.
    // Keep the ambient mode opaque even while a compositor changes effects.
    // A blur manager can disappear before a translucent buffer is replaced.
    property bool ambientColor: false
    // Opt-in, host-supplied metadata. An empty pair is the default. Never
    // interpret a theme accent or an image URL as a wallpaper palette.
    property list<color> wallpaperColors: []
    readonly property bool wallpaperActive: ambientColor && _effectsAllowed && !sampling
        && Window.window?.visible === true && Window.window.visibility !== Window.Minimized
        && wallpaperColors.length === 2
        && wallpaperColors[0].a === 1 && wallpaperColors[1].a === 1
    property bool allowUnblurredTint: false
    readonly property bool nativeTransparencyActive: nativeBlurActive
        || (!ambientColor && allowUnblurredTint && platform.enabled && platform.item?.composited === true)
    readonly property bool sampling: optics.sampling
    readonly property real tintStrength: Foundation.AppTheme.dark ? .92 : .90

    readonly property bool _effectsAllowed: visible && enabled && !Foundation.AppTheme.reduceTransparency
        && GraphicsInfo.api !== GraphicsInfo.Software && GraphicsInfo.api !== GraphicsInfo.Unknown
        && GraphicsInfo.api !== GraphicsInfo.Null
    // Only the original optical pass includes a neutral tint. The diffuse
    // pass is a premultiplied field with no pigment in transparent areas.
    readonly property real _overlayAlpha: sampling && !ambientColor ? optics.opacity * tintStrength : 0
    clip: nativeTransparencyActive
    color: nativeTransparencyActive
        ? Foundation.AppTheme.withAlpha(surfaceColor, (tintStrength - _overlayAlpha) / (1 - _overlayAlpha))
        : Foundation.AppTheme.opaque(surfaceColor)

    Loader {
        id: platform
        anchors.fill: parent
        active: !root.ambientColor
        sourceComponent: root.nativeBlur
        // Invalid or idle content affects only the same-window optics.
        enabled: root._effectsAllowed
    }

    // Two broad lobes of the host's colors, sampled once per change. Keep
    // the base fully opaque. This texture and the artwork pass are exclusive.
    Loader {
        anchors.fill: parent
        active: root.wallpaperActive
        sourceComponent: Item {
            id: field
            Canvas {
                id: mesh
                width: 8; height: 16
                smooth: true
                opacity: 1 - root.tintStrength
                transform: Scale {
                    xScale: field.width / mesh.width
                    yScale: field.height / mesh.height
                }
                Connections {
                    target: root
                    function onWallpaperColorsChanged() { mesh.requestPaint() }
                }
                onPaint: {
                    if (!root.wallpaperActive)
                        return
                    const first = root.wallpaperColors[0]
                    const second = root.wallpaperColors[1]
                    const ctx = getContext("2d")
                    for (let y = 0; y < height; ++y) {
                        const v = (y + .5) / height
                        for (let x = 0; x < width; ++x) {
                            const u = (x + .5) / width
                            const a = Math.exp(-.84 * u * u - 5.2 * (v - .16) ** 2)
                            const b = Math.exp(-.84 * (1 - u) ** 2 - 5.2 * (v - .84) ** 2)
                            const t = b / (a + b)
                            ctx.fillStyle = Qt.rgba(first.r + t * (second.r - first.r),
                                                    first.g + t * (second.g - first.g),
                                                    first.b + t * (second.b - first.b), 1)
                            ctx.fillRect(x, y, 1, 1)
                        }
                    }
                }
            }
        }
    }

    // In ambient mode this is exclusively a low-resolution texture source.
    // The existing mapping follows the real underlap and excludes our labels.
    LiquidSurface {
        id: optics
        anchors.fill: parent
        // Clip the antialiased perimeter at a translucent window edge.
        anchors.margins: root.nativeTransparencyActive ? -1 : 0
        radius: 0
        backdrop: root._effectsAllowed ? root.backdrop : null
        visible: sampling
        opacity: root.ambientColor ? 1 : .95
        tintColor: Foundation.AppTheme.opaque(root.surfaceColor)
        tintStrength: root.ambientColor ? 0 : root.tintStrength
        blurStrength: .25; diffuseStrength: 0; readability: 0
        refractionStrength: .8; edgeWidth: 10; magnification: 1
        reflectionStrength: 0; edgeShadeStrength: 0; rimColor: "transparent"
    }

    // Use a small grid for the local blur and linearly enlarge it once.
    // At 236 x 680 the two requested textures are 16 x 46 texels each.
    // Live sources rerender on damage, with no timer, readback or desktop copy.
    Loader {
        anchors.fill: parent
        active: root.ambientColor && root.sampling
        sourceComponent: Item {
            id: strip
            readonly property size grid: Qt.size(
                Math.max(8, Math.min(24, Math.ceil(width / 15))),
                Math.max(8, Math.min(80, Math.ceil(height / 15))))
            ShaderEffectSource {
                id: colors
                width: strip.grid.width; height: strip.grid.height
                textureSize: strip.grid
                sourceItem: optics
                hideSource: true; visible: false; smooth: true
                live: true; recursive: false
            }
            MultiEffect {
                id: lowPass
                width: colors.width; height: colors.height
                source: colors
                visible: false; autoPaddingEnabled: false
                blurEnabled: true; blurMax: 16; blur: .65
                saturation: .4
            }
            ShaderEffectSource {
                anchors.fill: parent
                textureSize: strip.grid
                sourceItem: lowPass
                hideSource: true; smooth: true
                live: true; recursive: false
                opacity: 1 - root.tintStrength
            }
        }
    }
}
