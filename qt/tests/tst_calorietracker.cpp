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
        CalorieTrackerModel model;
        const int beforeCals = model.selectedDayCalories();
        const int beforeCount = model.selectedDayEntries().size();

        model.addFood(QStringLiteral("ff-kfc-zinger"), QStringLiteral("Lunch"), 1.0);
        QCOMPARE(model.selectedDayEntries().size(), beforeCount + 1);
        QCOMPARE(model.selectedDayCalories(), beforeCals + 490);

        const QString insertedId = model.selectedDayEntries().first().toMap().value(QStringLiteral("id")).toString();
        model.removeEntry(insertedId);
        QCOMPARE(model.selectedDayEntries().size(), beforeCount);
        QCOMPARE(model.selectedDayCalories(), beforeCals);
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
