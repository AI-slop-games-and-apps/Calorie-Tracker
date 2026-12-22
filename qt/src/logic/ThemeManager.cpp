#include "ThemeManager.h"

#include <QGuiApplication>
#include <QPalette>
#include <QQuickStyle>
#include <QSettings>
#include <QStyleHints>
#include <QtGlobal>
#include <algorithm>
#include <cmath>

namespace calorielink {

ThemeManager *ThemeManager::s_instance = nullptr;

namespace {

double relativeLuminance(const QColor &c) {
    auto channel = [](double v) {
        return v <= 0.03928 ? v / 12.92 : std::pow((v + 0.055) / 1.055, 2.4);
    };
    return 0.2126 * channel(c.redF()) + 0.7152 * channel(c.greenF()) + 0.0722 * channel(c.blueF());
}

} // namespace

ThemeManager::ThemeManager(QObject *parent)
    : QObject(parent),
      m_desktopEnvironment(detectDesktopEnvironment()) {
    load();

    if (qGuiApp) {
        qGuiApp->installEventFilter(this);
        if (auto *hints = qGuiApp->styleHints()) {
            connect(hints, &QStyleHints::colorSchemeChanged, this, [this]() {
                if (m_themeMode == QLatin1String("system")) {
                    emit themeChanged();
                }
            });
        }
    }
}

void ThemeManager::setInstance(ThemeManager *instance) {
    s_instance = instance;
}

ThemeManager *ThemeManager::create(QQmlEngine *, QJSEngine *) {
    if (!s_instance) {
        s_instance = new ThemeManager();
    }
    QJSEngine::setObjectOwnership(s_instance, QJSEngine::CppOwnership);
    return s_instance;
}

void ThemeManager::applyStyle() {
    m_activeStyle = QStringLiteral("Material");
    QQuickStyle::setStyle(m_activeStyle);
    QQuickStyle::setFallbackStyle(QStringLiteral("Basic"));
}

QString ThemeManager::detectDesktopEnvironment() {
#if defined(Q_OS_ANDROID)
    return QStringLiteral("android");
#elif defined(Q_OS_WIN)
    return QStringLiteral("windows");
#elif defined(Q_OS_MACOS)
    return QStringLiteral("macos");
#else
    const QString desktop = (
        qEnvironmentVariable("XDG_CURRENT_DESKTOP") + QLatin1Char(':') +
        qEnvironmentVariable("XDG_SESSION_DESKTOP") + QLatin1Char(':') +
        qEnvironmentVariable("DESKTOP_SESSION")
    ).toLower();
    if (desktop.contains(QLatin1String("cutie"))) return QStringLiteral("cutie");
    if (desktop.contains(QLatin1String("kde")) || desktop.contains(QLatin1String("plasma"))) {
        return QStringLiteral("kde");
    }
    if (desktop.contains(QLatin1String("gnome")) || desktop.contains(QLatin1String("ubuntu")) ||
        desktop.contains(QLatin1String("phosh")) || desktop.contains(QLatin1String("xfce"))) {
        return QStringLiteral("gtk");
    }
    return QStringLiteral("other");
#endif
}

void ThemeManager::load() {
    QSettings settings;
    const QString defaultAccent = (m_desktopEnvironment == QLatin1String("cutie") ||
                                   m_desktopEnvironment == QLatin1String("kde") ||
                                   m_desktopEnvironment == QLatin1String("gtk"))
        ? QStringLiteral("system")
        : QStringLiteral("cobalt");

    const QString savedMode = settings.value(QStringLiteral("appearance/themeMode"), QStringLiteral("system")).toString();
    const QString savedAccent = settings.value(QStringLiteral("appearance/accentId"), defaultAccent).toString();

    if (savedMode == QLatin1String("light") || savedMode == QLatin1String("dark") || savedMode == QLatin1String("system")) {
        m_themeMode = savedMode;
    }
    if (savedAccent == QLatin1String("system") || savedAccent == QLatin1String("cobalt") ||
        savedAccent == QLatin1String("teal") || savedAccent == QLatin1String("sage") ||
        savedAccent == QLatin1String("indigo")) {
        m_accentId = savedAccent;
    }
}

void ThemeManager::save() const {
    QSettings settings;
    settings.setValue(QStringLiteral("appearance/themeMode"), m_themeMode);
    settings.setValue(QStringLiteral("appearance/accentId"), m_accentId);
}

void ThemeManager::setThemeMode(const QString &mode) {
    if (mode != QLatin1String("system") && mode != QLatin1String("light") && mode != QLatin1String("dark")) {
        return;
    }
    if (m_themeMode == mode) return;
    m_themeMode = mode;
    save();
    emit themeChanged();
}

void ThemeManager::setAccentId(const QString &accentId) {
    if (accentId != QLatin1String("system") && accentId != QLatin1String("cobalt") &&
        accentId != QLatin1String("teal") && accentId != QLatin1String("sage") &&
        accentId != QLatin1String("indigo")) {
        return;
    }
    if (m_accentId == accentId) return;
    m_accentId = accentId;
    save();
    emit themeChanged();
}

bool ThemeManager::effectiveDarkMode() const {
    if (m_themeMode == QLatin1String("dark")) return true;
    if (m_themeMode == QLatin1String("light")) return false;
    if (qGuiApp && qGuiApp->styleHints()) {
        const auto scheme = qGuiApp->styleHints()->colorScheme();
        if (scheme == Qt::ColorScheme::Dark) return true;
        if (scheme == Qt::ColorScheme::Light) return false;
    }
    if (qGuiApp) {
        return qGuiApp->palette().color(QPalette::Window).lightnessF() < 0.5;
    }
    return false;
}

void ThemeManager::toggleDarkMode() {
    setThemeMode(effectiveDarkMode() ? QStringLiteral("light") : QStringLiteral("dark"));
}

QColor ThemeManager::mixColor(const QColor &base, const QColor &overlay, double overlayWeight) {
    const double w = std::clamp(overlayWeight, 0.0, 1.0);
    return QColor::fromRgbF(
        base.redF() * (1.0 - w) + overlay.redF() * w,
        base.greenF() * (1.0 - w) + overlay.greenF() * w,
        base.blueF() * (1.0 - w) + overlay.blueF() * w,
        1.0
    );
}

double ThemeManager::contrastRatio(const QColor &a, const QColor &b) {
    const double la = relativeLuminance(a);
    const double lb = relativeLuminance(b);
    return (std::max(la, lb) + 0.05) / (std::min(la, lb) + 0.05);
}

QColor ThemeManager::resolveSystemAccentColor() const {
    if (!qGuiApp) return QColor();
    const QPalette pal = qGuiApp->palette();
#if QT_VERSION >= QT_VERSION_CHECK(6, 6, 0)
    QColor c = pal.color(QPalette::Accent);
    if (!c.isValid() || c.hslSaturation() < 20) {
        c = pal.color(QPalette::Highlight);
    }
#else
    QColor c = pal.color(QPalette::Highlight);
#endif
    if (c.isValid() && c.hslSaturation() >= 20 && c.lightness() >= 35 && c.lightness() <= 220) {
        return c;
    }
    return QColor();
}

QColor ThemeManager::deriveContrastAccent(const QColor &base, bool dark) const {
    const QColor fallback = dark ? QColor(QStringLiteral("#60A5FA")) : QColor(QStringLiteral("#2563EB"));
    if (!base.isValid()) return fallback;

    int h = 0, s = 0, l = 0;
    base.getHsl(&h, &s, &l);
    if (h < 0 || s < 20) return fallback;

    double lPct = (l / 255.0) * 100.0;
    QColor candidate = base;
    auto passes = [&](const QColor &col) {
        if (dark) {
            return contrastRatio(col, mixColor(QColor(QStringLiteral("#0B0F17")), col, 0.04)) >= 4.5 &&
                   contrastRatio(col, mixColor(QColor(QStringLiteral("#121722")), col, 0.045)) >= 4.5 &&
                   contrastRatio(col, mixColor(QColor(QStringLiteral("#181F2C")), col, 0.06)) >= 4.5;
        }
        return contrastRatio(col, mixColor(QColor(QStringLiteral("#F6F7F9")), col, 0.04)) >= 4.5 &&
               contrastRatio(col, mixColor(QColor(QStringLiteral("#FFFFFF")), col, 0.025)) >= 4.5 &&
               contrastRatio(col, mixColor(QColor(QStringLiteral("#F8F9FA")), col, 0.045)) >= 4.5;
    };

    while (!passes(candidate)) {
        lPct = dark ? lPct + 2.0 : lPct - 2.0;
        if (lPct < 10.0 || lPct > 90.0) return fallback;
        candidate = QColor::fromHsl(h, s, static_cast<int>(std::round((lPct / 100.0) * 255.0)));
    }
    return candidate;
}

QColor ThemeManager::accentColor() const {
    const bool dark = effectiveDarkMode();
    if (m_accentId == QLatin1String("system")) {
        return deriveContrastAccent(resolveSystemAccentColor(), dark);
    }
    if (m_accentId == QLatin1String("teal")) {
        return dark ? QColor(QStringLiteral("#2DD4BF")) : QColor(QStringLiteral("#0F766E"));
    }
    if (m_accentId == QLatin1String("sage")) {
        return dark ? QColor(QStringLiteral("#4ADE80")) : QColor(QStringLiteral("#147A39"));
    }
    if (m_accentId == QLatin1String("indigo")) {
        return dark ? QColor(QStringLiteral("#818CF8")) : QColor(QStringLiteral("#4F46E5"));
    }
    return dark ? QColor(QStringLiteral("#60A5FA")) : QColor(QStringLiteral("#2563EB"));
}

QColor ThemeManager::accentPressedColor() const {
    const bool dark = effectiveDarkMode();
    if (m_accentId == QLatin1String("teal")) {
        return dark ? QColor(QStringLiteral("#5EEAD4")) : QColor(QStringLiteral("#115E59"));
    }
    if (m_accentId == QLatin1String("sage")) {
        return dark ? QColor(QStringLiteral("#86EFAC")) : QColor(QStringLiteral("#166534"));
    }
    if (m_accentId == QLatin1String("indigo")) {
        return dark ? QColor(QStringLiteral("#A5B4FC")) : QColor(QStringLiteral("#4338CA"));
    }
    if (m_accentId == QLatin1String("cobalt")) {
        return dark ? QColor(QStringLiteral("#93C5FD")) : QColor(QStringLiteral("#1D4ED8"));
    }
    const QColor a = accentColor();
    return dark ? mixColor(a, QColor(Qt::white), 0.20) : mixColor(a, QColor(Qt::black), 0.15);
}

QColor ThemeManager::accentTonalColor() const {
    const bool dark = effectiveDarkMode();
    if (dark) {
        QColor c = accentColor();
        c.setAlpha(56);
        return c;
    }
    if (m_accentId == QLatin1String("teal")) return QColor(QStringLiteral("#CCFBF1"));
    if (m_accentId == QLatin1String("sage")) return QColor(QStringLiteral("#DCFCE7"));
    if (m_accentId == QLatin1String("indigo")) return QColor(QStringLiteral("#EEF2FF"));
    if (m_accentId == QLatin1String("cobalt")) return QColor(QStringLiteral("#EFF6FF"));
    return mixColor(QColor(Qt::white), accentColor(), 0.07);
}

QColor ThemeManager::accentBorderColor() const {
    const bool dark = effectiveDarkMode();
    if (dark) {
        QColor c = accentColor();
        c.setAlpha(115);
        return c;
    }
    if (m_accentId == QLatin1String("teal")) return QColor(QStringLiteral("#99F6E4"));
    if (m_accentId == QLatin1String("sage")) return QColor(QStringLiteral("#BBF7D0"));
    if (m_accentId == QLatin1String("indigo")) return QColor(QStringLiteral("#C7D2FE"));
    if (m_accentId == QLatin1String("cobalt")) return QColor(QStringLiteral("#BFDBFE"));
    return mixColor(QColor(Qt::white), accentColor(), 0.25);
}

QColor ThemeManager::onAccentColor() const {
    const QColor a = accentColor();
    const QColor lightText(QStringLiteral("#FFFFFF"));
    const QColor darkText(QStringLiteral("#0B0F17"));
    return contrastRatio(a, lightText) >= contrastRatio(a, darkText) ? lightText : darkText;
}

QColor ThemeManager::calorieTrackColor() const {
    QColor c = accentColor();
    c.setAlphaF(effectiveDarkMode() ? 0.18f : 0.14f);
    return c;
}

QColor ThemeManager::proteinColor() const {
    const bool dark = effectiveDarkMode();
    const bool isGreenOrTeal = (m_accentId == QLatin1String("teal") || m_accentId == QLatin1String("sage"));
    if (isGreenOrTeal) {
        return dark ? QColor(QStringLiteral("#FBBF24")) : QColor(QStringLiteral("#B45309"));
    }
    return dark ? QColor(QStringLiteral("#34D399")) : QColor(QStringLiteral("#0D9488"));
}

QColor ThemeManager::proteinTrackColor() const {
    QColor c = proteinColor();
    c.setAlphaF(effectiveDarkMode() ? 0.18f : 0.14f);
    return c;
}

QColor ThemeManager::carbsBarColor() const {
    return effectiveDarkMode() ? QColor(QStringLiteral("#F59E0B")) : QColor(QStringLiteral("#D97706"));
}

QColor ThemeManager::fatBarColor() const {
    return effectiveDarkMode() ? QColor(QStringLiteral("#FB7185")) : QColor(QStringLiteral("#E11D48"));
}

QColor ThemeManager::successColor() const {
    return effectiveDarkMode() ? QColor(QStringLiteral("#4ADE80")) : QColor(QStringLiteral("#16A34A"));
}

QColor ThemeManager::dangerColor() const {
    return effectiveDarkMode() ? QColor(QStringLiteral("#F87171")) : QColor(QStringLiteral("#DC2626"));
}

QColor ThemeManager::dangerTonalColor() const {
    QColor c = dangerColor();
    c.setAlphaF(effectiveDarkMode() ? 0.18f : 0.10f);
    return c;
}

QColor ThemeManager::canvasColor() const {
    return effectiveDarkMode()
        ? mixColor(QColor(QStringLiteral("#0B0F17")), accentColor(), 0.04)
        : mixColor(QColor(QStringLiteral("#F6F7F9")), accentColor(), 0.04);
}

QColor ThemeManager::surfaceColor() const {
    return effectiveDarkMode()
        ? mixColor(QColor(QStringLiteral("#121722")), accentColor(), 0.045)
        : mixColor(QColor(QStringLiteral("#FFFFFF")), accentColor(), 0.025);
}

QColor ThemeManager::surfaceSubtleColor() const {
    return effectiveDarkMode()
        ? mixColor(QColor(QStringLiteral("#181F2C")), accentColor(), 0.06)
        : mixColor(QColor(QStringLiteral("#F8F9FA")), accentColor(), 0.045);
}

QColor ThemeManager::surfaceMutedColor() const {
    return effectiveDarkMode()
        ? mixColor(QColor(QStringLiteral("#202938")), accentColor(), 0.075)
        : mixColor(QColor(QStringLiteral("#F1F3F5")), accentColor(), 0.06);
}

QColor ThemeManager::borderColor() const {
    return effectiveDarkMode()
        ? mixColor(QColor(QStringLiteral("#252E3F")), accentColor(), 0.10)
        : mixColor(QColor(QStringLiteral("#E4E7EC")), accentColor(), 0.08);
}

QColor ThemeManager::borderStrongColor() const {
    return effectiveDarkMode()
        ? mixColor(QColor(QStringLiteral("#344055")), accentColor(), 0.10)
        : mixColor(QColor(QStringLiteral("#CFD5DE")), accentColor(), 0.08);
}

QColor ThemeManager::textPrimaryColor() const {
    return effectiveDarkMode() ? QColor(QStringLiteral("#F1F5F9")) : QColor(QStringLiteral("#0F172A"));
}

QColor ThemeManager::textSecondaryColor() const {
    return effectiveDarkMode() ? QColor(QStringLiteral("#CBD5E1")) : QColor(QStringLiteral("#475569"));
}

QColor ThemeManager::textMutedColor() const {
    return effectiveDarkMode() ? QColor(QStringLiteral("#94A3B8")) : QColor(QStringLiteral("#64748B"));
}

bool ThemeManager::eventFilter(QObject *watched, QEvent *event) {
    if (event->type() == QEvent::ApplicationPaletteChange) {
        if (m_themeMode == QLatin1String("system") || m_accentId == QLatin1String("system")) {
            emit themeChanged();
        }
    }
    return QObject::eventFilter(watched, event);
}

} // namespace calorielink
