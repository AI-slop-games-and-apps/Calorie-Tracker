#include <QGuiApplication>
#include <QQmlApplicationEngine>

#include "CalorieTrackerModel.h"
#include "ThemeManager.h"

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("CalorieLink"));
    app.setApplicationName(QStringLiteral("CalorieLink"));
    app.setApplicationVersion(QStringLiteral("1.0.0"));

    calorielink::ThemeManager themeManager;
    themeManager.applyStyle();
    calorielink::ThemeManager::setInstance(&themeManager);

    calorielink::CalorieTrackerModel trackerModel;
    calorielink::CalorieTrackerModel::setInstance(&trackerModel);

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection
    );

    engine.loadFromModule(QStringLiteral("CalorieLink"), QStringLiteral("Main"));
    return app.exec();
}
