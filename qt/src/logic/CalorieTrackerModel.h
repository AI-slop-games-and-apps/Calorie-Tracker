#pragma once

#include <QDate>
#include <QJSEngine>
#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>
#include <vector>

namespace calorielink {

struct FoodCatalogItem {
    QString id;
    QString name;
    QString category; // south-indian, fast-food, drinks, staples
    QString servingLabel;
    int calories = 0;
    double protein = 0.0;
    double carbs = 0.0;
    double fat = 0.0;
};

struct LoggedEntry {
    QString id;
    QString dateKey;
    QString foodId;
    QString name;
    QString category;
    QString mealType;
    QString servingLabel;
    double servings = 1.0;
    int caloriesPerServing = 0;
    double proteinPerServing = 0.0;
};

class CalorieTrackerModel : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QString selectedDateKey READ selectedDateKey WRITE setSelectedDateKey NOTIFY dataChanged)
    Q_PROPERTY(QString selectedDateLabel READ selectedDateLabel NOTIFY dataChanged)
    Q_PROPERTY(int calorieGoal READ calorieGoal NOTIFY dataChanged)
    Q_PROPERTY(int proteinGoal READ proteinGoal NOTIFY dataChanged)
    Q_PROPERTY(int selectedDayCalories READ selectedDayCalories NOTIFY dataChanged)
    Q_PROPERTY(double selectedDayProtein READ selectedDayProtein NOTIFY dataChanged)
    Q_PROPERTY(QVariantList selectedDayEntries READ selectedDayEntries NOTIFY dataChanged)
    Q_PROPERTY(QVariantList catalogItems READ catalogItems NOTIFY catalogFilterChanged)
    Q_PROPERTY(QString categoryFilter READ categoryFilter WRITE setCategoryFilter NOTIFY catalogFilterChanged)
    Q_PROPERTY(QString searchQuery READ searchQuery WRITE setSearchQuery NOTIFY catalogFilterChanged)
    Q_PROPERTY(QString historyMonthTitle READ historyMonthTitle NOTIFY dataChanged)
    Q_PROPERTY(QVariantList monthCalendarCells READ monthCalendarCells NOTIFY dataChanged)
    Q_PROPERTY(bool demoMode READ demoMode NOTIFY dataChanged)
    Q_PROPERTY(bool showHeaderDemoButton READ showHeaderDemoButton NOTIFY dataChanged)

public:
    explicit CalorieTrackerModel(QObject *parent = nullptr);

    static void setInstance(CalorieTrackerModel *instance);
    static CalorieTrackerModel *create(QQmlEngine *qmlEngine, QJSEngine *jsEngine);

    QString selectedDateKey() const { return m_selectedDate.toString(Qt::ISODate); }
    void setSelectedDateKey(const QString &isoDate);
    QString selectedDateLabel() const;

    int calorieGoal() const { return m_calorieGoal; }
    int proteinGoal() const { return m_proteinGoal; }

    int selectedDayCalories() const;
    double selectedDayProtein() const;
    QVariantList selectedDayEntries() const;

    QVariantList catalogItems() const;
    QString categoryFilter() const { return m_categoryFilter; }
    void setCategoryFilter(const QString &category);
    QString searchQuery() const { return m_searchQuery; }
    void setSearchQuery(const QString &query);

    QString historyMonthTitle() const;
    QVariantList monthCalendarCells() const;
    bool demoMode() const { return m_demoMode; }
    bool showHeaderDemoButton() const { return m_demoMode && !m_hasLoggedFirstMeal; }

    Q_INVOKABLE void shiftDay(int deltaDays);
    Q_INVOKABLE void shiftMonth(int deltaMonths);
    Q_INVOKABLE void addFood(const QString &foodId, const QString &mealType, double servings);
    Q_INVOKABLE void addCustomFood(const QString &name, int calories, double protein, const QString &mealType);
    Q_INVOKABLE void removeEntry(const QString &entryId);
    Q_INVOKABLE void setGoals(int calorieGoal, int proteinGoal);
    Q_INVOKABLE void disableDemo();
    Q_INVOKABLE void enableDemo();

signals:
    void dataChanged();
    void catalogFilterChanged();

private:
    void initCatalog();
    void loadOrSeed();
    void save() const;
    void seedSampleMonth();

    QDate m_selectedDate;
    int m_viewYear = 2026;
    int m_viewMonth = 12;
    int m_calorieGoal = 2200;
    int m_proteinGoal = 120;
    bool m_demoMode = true;
    bool m_hasLoggedFirstMeal = false;
    QString m_categoryFilter = QStringLiteral("all");
    QString m_searchQuery;
    std::vector<FoodCatalogItem> m_catalog;
    std::vector<LoggedEntry> m_entries;

    static CalorieTrackerModel *s_instance;
};

} // namespace calorielink
