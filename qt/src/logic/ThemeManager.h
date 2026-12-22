#pragma once

#include <QColor>
#include <QEvent>
#include <QJSEngine>
#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QtQml/qqmlregistration.h>

namespace calorielink {

class ThemeManager : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QString themeMode READ themeMode WRITE setThemeMode NOTIFY themeChanged)
    Q_PROPERTY(QString accentId READ accentId WRITE setAccentId NOTIFY themeChanged)
    Q_PROPERTY(bool effectiveDarkMode READ effectiveDarkMode NOTIFY themeChanged)

    Q_PROPERTY(QColor accentColor READ accentColor NOTIFY themeChanged)
    Q_PROPERTY(QColor accentPressedColor READ accentPressedColor NOTIFY themeChanged)
    Q_PROPERTY(QColor accentTonalColor READ accentTonalColor NOTIFY themeChanged)
    Q_PROPERTY(QColor accentBorderColor READ accentBorderColor NOTIFY themeChanged)
    Q_PROPERTY(QColor onAccentColor READ onAccentColor NOTIFY themeChanged)

    Q_PROPERTY(QColor calorieTrackColor READ calorieTrackColor NOTIFY themeChanged)
    Q_PROPERTY(QColor proteinColor READ proteinColor NOTIFY themeChanged)
    Q_PROPERTY(QColor proteinTrackColor READ proteinTrackColor NOTIFY themeChanged)
    Q_PROPERTY(QColor carbsBarColor READ carbsBarColor NOTIFY themeChanged)
    Q_PROPERTY(QColor fatBarColor READ fatBarColor NOTIFY themeChanged)
    Q_PROPERTY(QColor successColor READ successColor NOTIFY themeChanged)
    Q_PROPERTY(QColor dangerColor READ dangerColor NOTIFY themeChanged)
    Q_PROPERTY(QColor dangerTonalColor READ dangerTonalColor NOTIFY themeChanged)

    Q_PROPERTY(QColor canvasColor READ canvasColor NOTIFY themeChanged)
    Q_PROPERTY(QColor surfaceColor READ surfaceColor NOTIFY themeChanged)
    Q_PROPERTY(QColor surfaceSubtleColor READ surfaceSubtleColor NOTIFY themeChanged)
    Q_PROPERTY(QColor surfaceMutedColor READ surfaceMutedColor NOTIFY themeChanged)
    Q_PROPERTY(QColor borderColor READ borderColor NOTIFY themeChanged)
    Q_PROPERTY(QColor borderStrongColor READ borderStrongColor NOTIFY themeChanged)

    Q_PROPERTY(QColor textPrimaryColor READ textPrimaryColor NOTIFY themeChanged)
    Q_PROPERTY(QColor textSecondaryColor READ textSecondaryColor NOTIFY themeChanged)
    Q_PROPERTY(QColor textMutedColor READ textMutedColor NOTIFY themeChanged)

    Q_PROPERTY(QString desktopEnvironment READ desktopEnvironment CONSTANT)
    Q_PROPERTY(QString activeStyle READ activeStyle CONSTANT)

public:
    explicit ThemeManager(QObject *parent = nullptr);

    static void setInstance(ThemeManager *instance);
    static ThemeManager *create(QQmlEngine *qmlEngine, QJSEngine *jsEngine);

    void applyStyle();

    QString themeMode() const { return m_themeMode; }
    void setThemeMode(const QString &mode);

    QString accentId() const { return m_accentId; }
    void setAccentId(const QString &accentId);

    bool effectiveDarkMode() const;

    Q_INVOKABLE void toggleDarkMode();

    QColor accentColor() const;
    QColor accentPressedColor() const;
    QColor accentTonalColor() const;
    QColor accentBorderColor() const;
    QColor onAccentColor() const;

    QColor calorieTrackColor() const;
    QColor proteinColor() const;
    QColor proteinTrackColor() const;
    QColor carbsBarColor() const;
    QColor fatBarColor() const;
    QColor successColor() const;
    QColor dangerColor() const;
    QColor dangerTonalColor() const;

    QColor canvasColor() const;
    QColor surfaceColor() const;
    QColor surfaceSubtleColor() const;
    QColor surfaceMutedColor() const;
    QColor borderColor() const;
    QColor borderStrongColor() const;

    QColor textPrimaryColor() const;
    QColor textSecondaryColor() const;
    QColor textMutedColor() const;

    QString desktopEnvironment() const { return m_desktopEnvironment; }
    QString activeStyle() const { return m_activeStyle; }

signals:
    void themeChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    static QString detectDesktopEnvironment();
    static QColor mixColor(const QColor &base, const QColor &overlay, double overlayWeight);
    static double contrastRatio(const QColor &a, const QColor &b);
    QColor resolveSystemAccentColor() const;
    QColor deriveContrastAccent(const QColor &base, bool dark) const;
    void load();
    void save() const;

    QString m_desktopEnvironment;
    QString m_activeStyle = QStringLiteral("Material");
    QString m_themeMode = QStringLiteral("system");
    QString m_accentId = QStringLiteral("cobalt");

    static ThemeManager *s_instance;
};

} // namespace calorielink
