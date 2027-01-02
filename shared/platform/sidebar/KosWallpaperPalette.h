#pragma once

#include <QColor>
#include <QDBusServiceWatcher>
#include <QtQmlIntegration/qqmlintegration.h>

// Optional client for the host's two confirmed wallpaper swatches. One per
// engine. No desktop paths, activation, polling, or synchronous data calls.
class KosWallpaperPalette : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QList<QColor> colors READ colors NOTIFY colorsChanged FINAL)

public:
    explicit KosWallpaperPalette(QObject *parent = nullptr);
    QList<QColor> colors() const { return m_colors; }

signals:
    void colorsChanged();

private slots:
    void received(const QByteArray &rgb);

private:
    void refresh();
    void update(const QByteArray &rgb);
    QList<QColor> m_colors;
    QDBusServiceWatcher m_owner;
    quint64 m_generation = 0;
    bool m_busy = false;
    bool m_dirty = false;
};
