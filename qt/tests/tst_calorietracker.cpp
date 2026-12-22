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
        model.setSearchQuery(QStringLiteral("dosa"));
        QVERIFY(!model.catalogItems().isEmpty());

        model.setSearchQuery(QStringLiteral("kfc"));
        QVERIFY(!model.catalogItems().isEmpty());

        model.setSearchQuery(QStringLiteral("coca-cola"));
        QVERIFY(!model.catalogItems().isEmpty());

        model.setSearchQuery(QStringLiteral("pepsi"));
        QVERIFY(!model.catalogItems().isEmpty());
    }

    void testAddAndRemoveFoodUpdatesTotals() {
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

        const QString insertedId = model.selectedDayEntries().first().toMap().value(QStringLiteral("id")).toString();
        model.removeEntry(insertedId);
        QCOMPARE(model.selectedDayEntries().size(), 0);
        QCOMPARE(model.selectedDayCalories(), 0);

        // Re-enabling demo from Settings keeps header button hidden after first meal
        model.enableDemo();
        QVERIFY(model.demoMode());
        QVERIFY(!model.showHeaderDemoButton());

        model.disableDemo();
        QVERIFY(!model.demoMode());
        QCOMPARE(model.selectedDayEntries().size(), 0);
    }

    void testGoalsAndCalendarCells() {
        CalorieTrackerModel model;
        model.setGoals(2500, 150);
        QCOMPARE(model.calorieGoal(), 2500);
        QCOMPARE(model.proteinGoal(), 150);

        const QVariantList cells = model.monthCalendarCells();
        QVERIFY(cells.size() == 35 || cells.size() == 42);
    }
};

QTEST_MAIN(CalorieTrackerTest)
#include "tst_calorietracker.moc"
