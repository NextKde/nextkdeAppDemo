#pragma once

#include <QList>
#include <QPointer>
#include <QQuickItem>
#include <QSet>
#include <QtQmlIntegration/qqmlintegration.h>

struct wl_registry;

// A non-painting marker for the single blur region owned by the main window.
class KosSidebarBlur : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool active READ active NOTIFY activeChanged FINAL)
    Q_PROPERTY(bool composited READ composited NOTIFY compositedChanged FINAL)

public:
    explicit KosSidebarBlur(QQuickItem *parent = nullptr);
    ~KosSidebarBlur() override;

    bool active() const { return !m_region.isEmpty(); }
    bool composited() const { return m_composited; }

signals:
    void activeChanged();
    void compositedChanged();

private:
    void attach(QQuickWindow *window);
    void watchParents();
    void sync();
    bool eventFilter(QObject *object, QEvent *event) override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

    QList<QMetaObject::Connection> m_parents;
    QPointer<QQuickWindow> m_window;
    QRect m_region;
    qreal m_dpr = 0;
    wl_registry *m_registry = nullptr;
    QSet<quint32> m_managers;
    bool m_x11 = false;
    bool m_composited = false;
};
