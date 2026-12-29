#include "KosSidebarBlur.h"

#include <QQuickWindow>

#if defined(KOS_HAVE_KWIN_BLUR) && defined(QT_FEATURE_wayland) && QT_FEATURE_wayland == 1
#include <KWindowEffects>
#include <QDBusConnectionInterface>
#include <QDBusServiceWatcher>
#include <QtGui/qguiapplication_platform.h>
#include <wayland-client.h>
#include <utility>

KosSidebarBlur::KosSidebarBlur(QQuickItem *parent) : QQuickItem(parent)
{
    auto *wayland = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>();
    if (!wayland || !wayland->display())
        return;

    const auto bus = QDBusConnection::sessionBus();
    if (!bus.interface())
        return;
    const auto service = QStringLiteral("org.kde.KWin");
    auto *watcher = new QDBusServiceWatcher(service, bus, QDBusServiceWatcher::WatchForOwnerChange, this);
    connect(watcher, &QDBusServiceWatcher::serviceOwnerChanged, this,
            [this](const QString &, const QString &, const QString &owner) {
        m_kwin = !owner.isEmpty();
        sync();
    });
    m_kwin = bus.interface()->isServiceRegistered(service).value();

    // KF6 reports availability but has no change signal. Observe only the
    // announcement/removal of the protocols, leaving all binding to KF6.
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
    if (!m_registry)
        return;
    wl_registry_add_listener(m_registry, &listener, this);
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
    if (m_registry)
        wl_registry_destroy(m_registry);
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
    if (m_kwin && !m_managers.isEmpty() && w && w->isVisible() && w->handle()
        && w->visibility() != QWindow::Minimized && w->visibility() != QWindow::FullScreen
        && isVisible() && isEnabled() && w->format().alphaBufferSize() > 0
        && KWindowEffects::isEffectAvailable(KWindowEffects::BlurBehind)) {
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
    const bool wasActive = active();
    const qreal dpr = w ? w->devicePixelRatio() : 0;
    if (next == m_region && (!wasActive || m_dpr == dpr))
        return;
    m_region = next;
    m_dpr = dpr;
    if (w)
        KWindowEffects::enableBlurBehind(w, active(), QRegion(m_region));
    if (wasActive != active())
        emit activeChanged();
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
