#include "KosWallpaperPalette.h"

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>

namespace {
const QString name = QStringLiteral("org.nextkde.WallpaperPalette1");
const QString path = QStringLiteral("/org/nextkde/WallpaperPalette1");
}

KosWallpaperPalette::KosWallpaperPalette(QObject *parent)
    : QObject(parent)
    , m_owner(name, QDBusConnection::sessionBus(), QDBusServiceWatcher::WatchForOwnerChange)
{
    auto bus = QDBusConnection::sessionBus();
    if (!bus.isConnected())
        return;
    connect(&m_owner, &QDBusServiceWatcher::serviceOwnerChanged, this,
            [this](const QString &, const QString &, const QString &owner) {
        ++m_generation;
        m_dirty = false;
        update({});
        if (!owner.isEmpty())
            refresh();
    });
    if (bus.connect(name, path, name, QStringLiteral("Changed"),
                    QStringLiteral("ay"), this, SLOT(received(QByteArray))))
        refresh();
}

void KosWallpaperPalette::received(const QByteArray &rgb)
{
    // A signal already carries the complete cache. No second round trip and
    // a delayed reply to the initial Read cannot override this notification.
    ++m_generation;
    m_dirty = false;
    update(rgb);
}

void KosWallpaperPalette::refresh()
{
    // At most one pending call. Discard a reply superseded by a newer event,
    // including an owner disappearing before it replies.
    ++m_generation;
    if (m_busy) {
        m_dirty = true;
        return;
    }
    m_busy = true;
    auto call = QDBusMessage::createMethodCall(name, path, name, QStringLiteral("Read"));
    call.setAutoStartService(false);
    auto *pending = new QDBusPendingCallWatcher(
        QDBusConnection::sessionBus().asyncCall(call, 5000), this);
    connect(pending, &QDBusPendingCallWatcher::finished, this,
            [this, generation = m_generation](QDBusPendingCallWatcher *finished) {
        m_busy = false;
        finished->deleteLater();
        if (generation == m_generation) {
            const QDBusPendingReply<QByteArray> reply = *finished;
            update(reply.isValid() && finished->reply().signature() == QStringLiteral("ay")
                       ? reply.value() : QByteArray{});
        }
        if (m_dirty) {
            m_dirty = false;
            refresh();
        }
    });
}

void KosWallpaperPalette::update(const QByteArray &rgb)
{
    QList<QColor> next;
    if (rgb.size() == 6) {
        const auto *p = reinterpret_cast<const uchar *>(rgb.constData());
        next = {QColor(p[0], p[1], p[2]), QColor(p[3], p[4], p[5])};
    }
    if (next != m_colors) {
        m_colors = next;
        emit colorsChanged();
    }
}
