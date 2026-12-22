#include <QtTest>
#include <QCoreApplication>
#include <QSettings>

#include "CalorieTrackerModel.h"

using calorielink::CalorieTrackerModel;

class CalorieTrackerTest : public QObject {
    Q_OBJECT

private slots:
    void initTestCase() {
        QCoreApplication::setOrganizationName(QStringLiteral("CalorieLinkTest"));
        QCoreApplication::setApplicationName(QStringLiteral("CalorieLinkUnitTest"));
        QSettings().clear();
    }

    void testCatalogContainsSouthIndianAndFastFood() {
        CalorieTrackerModel model;
        model.setCategoryFilter(QStringLiteral("all"));
        QVERIFY(model.catalogItems().size() >= 50);

        model.setSearchQuery(QStringLiteral("dosa"));
        QVERIFY(!model.catalogItems().isEmpty());

        model.setSearchQuery(QStringLiteral("kfc"));
        QVERIFY(!model.catalogItems().isEmpty());

        model.setSearchQuery(QStringLiteral("coca-cola"));
        QVERIFY(!model.catalogItems().isEmpty());

        model.setSearchQuery(QStringLiteral("pepsi"));
        QVERIFY(!model.catalogItems().isEmpty());
    }

    void testAddSteppingAndRemoveFoodUpdatesTotals() {
        QSettings().clear();
        CalorieTrackerModel model;
        QVERIFY(model.demoMode());
        QVERIFY(model.showHeaderDemoButton());

        // Adding first meal clears all demo mock entries and hides header demo button
        model.addFood(QStringLiteral("ff-kfc-zinger"), QStringLiteral("Lunch"), 1.0);
        QVERIFY(!model.demoMode());
        QVERIFY(!model.showHeaderDemoButton());
        QCOMPARE(model.selectedDayEntries().size(), 1);
        QCOMPARE(model.selectedDayCalories(), 490);
        QCOMPARE(model.selectedDayCarbs(), 45.0);
        QCOMPARE(model.selectedDayFat(), 23.0);

        const QString insertedId = model.selectedDayEntries().first().toMap().value(QStringLiteral("id")).toString();
        model.updateEntryServings(insertedId, 1.5);
        QCOMPARE(model.selectedDayCalories(), 735);

        model.removeEntry(insertedId);
        QCOMPARE(model.selectedDayEntries().size(), 0);
        QCOMPARE(model.selectedDayCalories(), 0);

        // Custom food saved to catalog
        model.addCustomFoodDetailed(QStringLiteral("Homemade Pongal"), QStringLiteral("1 bowl"), 310, 9.5, 44.0, 10.0, QStringLiteral("Breakfast"), true);
        QCOMPARE(model.selectedDayEntries().size(), 1);
        QCOMPARE(model.selectedDayCalories(), 310);

        // Re-enabling demo from Settings keeps header button hidden after first meal
        model.enableDemo();
        QVERIFY(model.demoMode());
        QVERIFY(!model.showHeaderDemoButton());

        model.disableDemo();
        QVERIFY(!model.demoMode());
        QCOMPARE(model.selectedDayEntries().size(), 0);
    }

    void testGoalsCalculatorAndCalendarCells() {
        CalorieTrackerModel model;
        model.setGoals(2500, 150);
        QCOMPARE(model.calorieGoal(), 2500);
        QCOMPARE(model.proteinGoal(), 150);

        const QVariantMap rec = model.calculateRecommendedGoals(28, 174, 74, QStringLiteral("male"), QStringLiteral("moderate"), QStringLiteral("maintain"));
        QVERIFY(rec.value(QStringLiteral("calorieGoal")).toInt() >= 1200);
        QVERIFY(rec.value(QStringLiteral("proteinGoal")).toInt() >= 45);
        QVERIFY(rec.value(QStringLiteral("carbsGoal")).toInt() >= 50);
        QVERIFY(rec.value(QStringLiteral("fatGoal")).toInt() >= 35);

        const QVariantList cells = model.monthCalendarCells();
        QVERIFY(cells.size() == 35 || cells.size() == 42);

        const QVariantMap dayInfo = model.daySummaryForDate(model.selectedDateKey());
        QCOMPARE(dayInfo.value(QStringLiteral("dateKey")).toString(), model.selectedDateKey());
    }
};

QTEST_MAIN(CalorieTrackerTest)
#include "tst_calorietracker.moc"
