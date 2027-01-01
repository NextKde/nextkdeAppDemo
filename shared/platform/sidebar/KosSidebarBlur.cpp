#include "KosSidebarBlur.h"

#include <QQuickWindow>

#if defined(KOS_HAVE_WAYLAND_BLUR) && defined(QT_FEATURE_wayland) && QT_FEATURE_wayland == 1
#include <QtGui/qguiapplication_platform.h>
#include <wayland-client.h>
#define KOS_USE_WAYLAND_BLUR
#endif

#if defined(KOS_HAVE_X11_BLUR) && __has_include(<config-kwindowsystem.h>)
#include <config-kwindowsystem.h>
#if KWINDOWSYSTEM_HAVE_X11
#include <KX11Extras>
#define KOS_USE_X11_BLUR
#endif
#endif

#if defined(KOS_USE_WAYLAND_BLUR) || defined(KOS_USE_X11_BLUR)
#include <KWindowEffects>
#include <QGuiApplication>
#include <utility>

KosSidebarBlur::KosSidebarBlur(QQuickItem *parent) : QQuickItem(parent)
{
#if defined(KOS_USE_X11_BLUR)
    m_x11 = QGuiApplication::platformName() == QLatin1String("xcb");
    if (m_x11)
        connect(KX11Extras::self(), &KX11Extras::compositingChanged, this, &KosSidebarBlur::sync);
#endif
#if defined(KOS_USE_WAYLAND_BLUR)
    if (auto *wayland = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>();
        wayland && wayland->display()) {
        // Flatpak's session bus may hide org.kde.KWin. The compositor advertises
        // its capabilities on this very connection. KF6 owns the protocol binding.
        KWindowEffects::isEffectAvailable(KWindowEffects::BlurBehind);
        static constexpr wl_registry_listener listener = {
            [](void *data, wl_registry *, quint32 name, const char *interface, quint32) {
                if (qstrcmp(interface, "org_kde_kwin_blur_manager") && qstrcmp(interface, "ext_background_effect_manager_v1"))
                    return;
                auto *self = static_cast<KosSidebarBlur *>(data);
                self->m_managers.insert(name);
                QMetaObject::invokeMethod(self, &KosSidebarBlur::sync, Qt::QueuedConnection);
            },
            [](void *data, wl_registry *, quint32 name) {
                auto *self = static_cast<KosSidebarBlur *>(data);
                if (self->m_managers.remove(name))
                    QMetaObject::invokeMethod(self, &KosSidebarBlur::sync, Qt::QueuedConnection);
            }
        };
        m_registry = wl_display_get_registry(wayland->display());
        if (m_registry)
            wl_registry_add_listener(m_registry, &listener, this);
    }
#endif
    if (!m_registry && !m_x11)
        return;
    connect(this, &QQuickItem::windowChanged, this, &KosSidebarBlur::attach);
    connect(this, &QQuickItem::visibleChanged, this, &KosSidebarBlur::sync);
    connect(this, &QQuickItem::enabledChanged, this, &KosSidebarBlur::sync);
    connect(this, &QQuickItem::parentChanged, this, &KosSidebarBlur::watchParents);
    watchParents();
    attach(window());
}

KosSidebarBlur::~KosSidebarBlur()
{
    attach(nullptr);
#if defined(KOS_USE_WAYLAND_BLUR)
    if (m_registry)
        wl_registry_destroy(m_registry);
#endif
}

void KosSidebarBlur::attach(QQuickWindow *window)
{
    if (m_window) {
        m_window->removeEventFilter(this);
        disconnect(m_window, &QWindow::visibilityChanged, this, &KosSidebarBlur::sync);
        if (active())
            KWindowEffects::enableBlurBehind(m_window, false);
    }
    m_window = window;
    m_dpr = 0;
    if (window) {
        window->installEventFilter(this);
        connect(window, &QWindow::visibilityChanged, this, &KosSidebarBlur::sync);
    }
    sync();
}

void KosSidebarBlur::watchParents()
{
    // A Loader can move with its parent without its own geometry changing.
    for (const auto &connection : std::as_const(m_parents))
        disconnect(connection);
    m_parents.clear();
    for (auto *item = parentItem(); item; item = item->parentItem()) {
        m_parents << connect(item, &QQuickItem::parentChanged, this, &KosSidebarBlur::watchParents)
                  << connect(item, &QQuickItem::xChanged, this, &KosSidebarBlur::sync)
                  << connect(item, &QQuickItem::yChanged, this, &KosSidebarBlur::sync)
                  << connect(item, &QQuickItem::clipChanged, this, &KosSidebarBlur::sync)
                  << connect(item, &QQuickItem::widthChanged, this, &KosSidebarBlur::sync)
                  << connect(item, &QQuickItem::heightChanged, this, &KosSidebarBlur::sync);
    }
    sync();
}

void KosSidebarBlur::sync()
{
    auto *w = m_window.data();
    QRect next;
    // A delayed Wayland frame callback can temporarily clear isExposed()
    // while the window is still on screen. Keep its base alpha stable.
    // A mapped Wayland window on our display already has a compositor.
    // Blur managers advertise a separate, optional effect. X11 needs an
    // explicit compositing manager for alpha to work.
    bool canComposite = m_registry != nullptr;
    bool hasBlurManager = !m_managers.isEmpty();
#if defined(KOS_USE_X11_BLUR)
    if (m_x11) {
        canComposite = KX11Extras::compositingActive();
        hasBlurManager = canComposite;
    }
#endif
    if (canComposite && w && w->isVisible() && w->handle()
        && w->visibility() != QWindow::Minimized && w->visibility() != QWindow::FullScreen
        && isVisible() && isEnabled() && w->format().alphaBufferSize() > 0) {
        // KF6 takes logical client coordinates. An empty enabled region means
        // the entire window, so explicitly disable when clipped to nothing.
        auto bounds = mapRectToScene(boundingRect()).intersected(QRectF(QPointF(), w->size()));
        for (auto *item = parentItem(); item && !bounds.isEmpty(); item = item->parentItem()) {
            if (item->clip())
                bounds = bounds.intersected(item->mapRectToScene(item->clipRect()));
        }
        if (!bounds.isEmpty())
            next = bounds.toAlignedRect();
    }
    const bool composited = !next.isEmpty();
    if (composited && (!hasBlurManager || !KWindowEffects::isEffectAvailable(KWindowEffects::BlurBehind)))
        next = {};
    // The QML surface clips to the usable alpha area. Changing clip calls
    // sync() from watchParents(), so publish one coherent state before
    // notifying bindings, including transitions out of fullscreen.
    const bool wasActive = active();
    const bool alphaChanged = m_composited != composited;
    const qreal dpr = w ? w->devicePixelRatio() : 0;
    const bool regionChanged = next != m_region || (wasActive && m_dpr != dpr);
    if (!alphaChanged && !regionChanged)
        return;
    m_composited = composited;
    m_region = next;
    m_dpr = dpr;
    if (w && regionChanged)
        KWindowEffects::enableBlurBehind(w, active(), QRegion(m_region));
    if (wasActive != active())
        emit activeChanged();
    if (alphaChanged)
        emit compositedChanged();
}

bool KosSidebarBlur::eventFilter(QObject *object, QEvent *event)
{
    if (object == m_window && (event->type() == QEvent::Expose || event->type() == QEvent::Resize
                               || event->type() == QEvent::DevicePixelRatioChange))
        sync();
    return QQuickItem::eventFilter(object, event);
}

void KosSidebarBlur::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    sync();
}

#else

KosSidebarBlur::KosSidebarBlur(QQuickItem *parent) : QQuickItem(parent) {}
KosSidebarBlur::~KosSidebarBlur() = default;

bool KosSidebarBlur::eventFilter(QObject *object, QEvent *event) { return QQuickItem::eventFilter(object, event); }

void KosSidebarBlur::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
}

#endif
