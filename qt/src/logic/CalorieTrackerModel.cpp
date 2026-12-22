#include "CalorieTrackerModel.h"

#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QSettings>
#include <QUuid>
#include <algorithm>
#include <cmath>

namespace calorielink {

CalorieTrackerModel *CalorieTrackerModel::s_instance = nullptr;

CalorieTrackerModel::CalorieTrackerModel(QObject *parent)
    : QObject(parent),
      m_selectedDate(QDate::currentDate()) {
    m_viewYear = m_selectedDate.year();
    m_viewMonth = m_selectedDate.month();
    initCatalog();
    loadOrSeed();
}

void CalorieTrackerModel::setInstance(CalorieTrackerModel *instance) {
    s_instance = instance;
}

CalorieTrackerModel *CalorieTrackerModel::create(QQmlEngine *, QJSEngine *) {
    if (!s_instance) {
        s_instance = new CalorieTrackerModel();
    }
    QJSEngine::setObjectOwnership(s_instance, QJSEngine::CppOwnership);
    return s_instance;
}

void CalorieTrackerModel::initCatalog() {
    m_catalog = {
        {QStringLiteral("si-idli"), QStringLiteral("Steamed Idli (2 pcs)"), QStringLiteral("south-indian"), QStringLiteral("2 pieces (120g)"), 146, 4.8, 29, 0.6},
        {QStringLiteral("si-masala-dosa"), QStringLiteral("Masala Dosa"), QStringLiteral("south-indian"), QStringLiteral("1 dosa with masala"), 385, 8.6, 56, 14},
        {QStringLiteral("si-plain-dosa"), QStringLiteral("Plain Dosa"), QStringLiteral("south-indian"), QStringLiteral("1 medium dosa"), 168, 4.2, 28, 4.5},
        {QStringLiteral("si-medu-vada"), QStringLiteral("Medu Vada (2 pcs)"), QStringLiteral("south-indian"), QStringLiteral("2 crispy vadas"), 294, 8.4, 30, 15.5},
        {QStringLiteral("si-sambar"), QStringLiteral("Tiffin Sambar"), QStringLiteral("south-indian"), QStringLiteral("1 bowl (180ml)"), 115, 5.2, 17, 2.8},
        {QStringLiteral("si-ven-pongal"), QStringLiteral("Ven Pongal"), QStringLiteral("south-indian"), QStringLiteral("1 bowl (220g)"), 340, 9.4, 46, 13},
        {QStringLiteral("si-puttu-kadala"), QStringLiteral("Puttu & Kadala Curry"), QStringLiteral("south-indian"), QStringLiteral("1 serving"), 445, 14.5, 68, 12.5},
        {QStringLiteral("si-chicken-biryani"), QStringLiteral("South Indian Chicken Biryani"), QStringLiteral("south-indian"), QStringLiteral("1 plate (350g)"), 560, 28.0, 62, 21},
        {QStringLiteral("si-curd-rice"), QStringLiteral("Curd Rice"), QStringLiteral("south-indian"), QStringLiteral("1 bowl (250g)"), 275, 8.5, 44, 6.8},
        {QStringLiteral("si-filter-coffee"), QStringLiteral("South Indian Filter Coffee"), QStringLiteral("south-indian"), QStringLiteral("1 tumbler (150ml)"), 92, 3.1, 12, 3.4},
        {QStringLiteral("ff-kfc-zinger"), QStringLiteral("KFC Zinger Burger"), QStringLiteral("fast-food"), QStringLiteral("1 burger (195g)"), 490, 24.0, 45, 23},
        {QStringLiteral("ff-kfc-hc-1pc"), QStringLiteral("KFC Hot & Crispy Chicken (1 pc)"), QStringLiteral("fast-food"), QStringLiteral("1 piece"), 320, 21.0, 11, 21},
        {QStringLiteral("ff-kfc-hc-2pc"), QStringLiteral("KFC Hot & Crispy Chicken (2 pcs)"), QStringLiteral("fast-food"), QStringLiteral("2 pieces"), 640, 42.0, 22, 42},
        {QStringLiteral("ff-kfc-popcorn"), QStringLiteral("KFC Popcorn Chicken (Regular)"), QStringLiteral("fast-food"), QStringLiteral("1 regular box"), 360, 19.0, 22, 22},
        {QStringLiteral("ff-kfc-fries"), QStringLiteral("KFC French Fries (Medium)"), QStringLiteral("fast-food"), QStringLiteral("1 medium pack"), 330, 4.5, 43, 15.5},
        {QStringLiteral("ff-shawarma"), QStringLiteral("Chicken Shawarma Roll"), QStringLiteral("fast-food"), QStringLiteral("1 roll"), 430, 26.0, 38, 19},
        {QStringLiteral("dr-coca-cola-can"), QStringLiteral("Coca-Cola Original (330ml Can)"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 139, 0.0, 35, 0},
        {QStringLiteral("dr-coca-cola-zero"), QStringLiteral("Coca-Cola Zero Sugar (330ml Can)"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 1, 0.0, 0, 0},
        {QStringLiteral("dr-pepsi-can"), QStringLiteral("Pepsi Regular (330ml Can)"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 142, 0.0, 36, 0},
        {QStringLiteral("dr-pepsi-black"), QStringLiteral("Pepsi Black Zero Sugar (330ml Can)"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 0, 0.0, 0, 0},
        {QStringLiteral("dr-whey-shake"), QStringLiteral("Whey Protein Shake (1 Scoop)"), QStringLiteral("drinks"), QStringLiteral("1 scoop (300ml)"), 120, 24.0, 3, 1.5},
        {QStringLiteral("st-boiled-eggs"), QStringLiteral("Boiled Eggs (2 large)"), QStringLiteral("staples"), QStringLiteral("2 eggs"), 155, 12.6, 1.1, 10.6},
        {QStringLiteral("st-grilled-chicken"), QStringLiteral("Grilled Chicken Breast (150g)"), QStringLiteral("staples"), QStringLiteral("150g cooked"), 248, 46.5, 0, 5.4},
    };
}

void CalorieTrackerModel::loadOrSeed() {
    QSettings settings;
    m_calorieGoal = std::clamp(settings.value(QStringLiteral("goals/calories"), 2200).toInt(), 800, 8000);
    m_proteinGoal = std::clamp(settings.value(QStringLiteral("goals/protein"), 120).toInt(), 20, 400);

    const QByteArray raw = settings.value(QStringLiteral("logs/entriesJson")).toByteArray();
    const bool hasSavedState = settings.contains(QStringLiteral("logs/entriesJson"));
    if (hasSavedState) {
        m_demoMode = settings.value(QStringLiteral("demo/enabled"), false).toBool();
        m_hasLoggedFirstMeal = settings.value(QStringLiteral("demo/hasLoggedFirstMeal"), false).toBool();
        const QJsonDocument doc = QJsonDocument::fromJson(raw);
        if (doc.isArray()) {
            m_entries.clear();
            for (const QJsonValue &val : doc.array()) {
                const QJsonObject obj = val.toObject();
                LoggedEntry e;
                e.id = obj.value(QStringLiteral("id")).toString();
                e.dateKey = obj.value(QStringLiteral("dateKey")).toString();
                e.foodId = obj.value(QStringLiteral("foodId")).toString();
                e.name = obj.value(QStringLiteral("name")).toString();
                e.category = obj.value(QStringLiteral("category")).toString();
                e.mealType = obj.value(QStringLiteral("mealType")).toString();
                e.servingLabel = obj.value(QStringLiteral("servingLabel")).toString();
                e.servings = obj.value(QStringLiteral("servings")).toDouble(1.0);
                e.caloriesPerServing = obj.value(QStringLiteral("caloriesPerServing")).toInt();
                e.proteinPerServing = obj.value(QStringLiteral("proteinPerServing")).toDouble();
                m_entries.push_back(e);
            }
            return;
        }
    }

    m_demoMode = true;
    m_hasLoggedFirstMeal = false;
    seedSampleMonth();
    save();
}

void CalorieTrackerModel::seedSampleMonth() {
    m_entries.clear();
    const QDate today = QDate::currentDate();
    auto pushById = [&](const QString &dateKey, const QString &foodId, const QString &mealType, double servings) {
        for (const auto &item : m_catalog) {
            if (item.id == foodId) {
                LoggedEntry e;
                e.id = QUuid::createUuid().toString(QUuid::WithoutBraces);
                e.dateKey = dateKey;
                e.foodId = item.id;
                e.name = item.name;
                e.category = item.category;
                e.mealType = mealType;
                e.servingLabel = item.servingLabel;
                e.servings = servings;
                e.caloriesPerServing = item.calories;
                e.proteinPerServing = item.protein;
                m_entries.push_back(e);
                break;
            }
        }
    };

    const QString todayKey = today.toString(Qt::ISODate);
    pushById(todayKey, QStringLiteral("si-masala-dosa"), QStringLiteral("Breakfast"), 1.0);
    pushById(todayKey, QStringLiteral("si-sambar"), QStringLiteral("Breakfast"), 1.0);
    pushById(todayKey, QStringLiteral("si-filter-coffee"), QStringLiteral("Breakfast"), 1.0);
    pushById(todayKey, QStringLiteral("ff-kfc-zinger"), QStringLiteral("Lunch"), 1.0);
    pushById(todayKey, QStringLiteral("dr-coca-cola-can"), QStringLiteral("Lunch"), 1.0);
    pushById(todayKey, QStringLiteral("dr-whey-shake"), QStringLiteral("Snack"), 1.0);

    for (int d = 1; d < today.day(); ++d) {
        if (d % 5 == 0) continue;
        const QString key = QDate(today.year(), today.month(), d).toString(Qt::ISODate);
        if (d % 2 == 0) {
            pushById(key, QStringLiteral("si-idli"), QStringLiteral("Breakfast"), 1.5);
            pushById(key, QStringLiteral("si-chicken-biryani"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("dr-pepsi-can"), QStringLiteral("Snack"), 1.0);
            pushById(key, QStringLiteral("st-grilled-chicken"), QStringLiteral("Dinner"), 1.0);
        } else {
            pushById(key, QStringLiteral("si-puttu-kadala"), QStringLiteral("Breakfast"), 1.0);
            pushById(key, QStringLiteral("ff-kfc-hc-2pc"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("dr-coca-cola-can"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("dr-whey-shake"), QStringLiteral("Snack"), 1.0);
        }
    }
}

void CalorieTrackerModel::save() const {
    QSettings settings;
    settings.setValue(QStringLiteral("goals/calories"), m_calorieGoal);
    settings.setValue(QStringLiteral("goals/protein"), m_proteinGoal);
    settings.setValue(QStringLiteral("demo/enabled"), m_demoMode);
    settings.setValue(QStringLiteral("demo/hasLoggedFirstMeal"), m_hasLoggedFirstMeal);

    QJsonArray arr;
    for (const auto &e : m_entries) {
        QJsonObject obj;
        obj[QStringLiteral("id")] = e.id;
        obj[QStringLiteral("dateKey")] = e.dateKey;
        obj[QStringLiteral("foodId")] = e.foodId;
        obj[QStringLiteral("name")] = e.name;
        obj[QStringLiteral("category")] = e.category;
        obj[QStringLiteral("mealType")] = e.mealType;
        obj[QStringLiteral("servingLabel")] = e.servingLabel;
        obj[QStringLiteral("servings")] = e.servings;
        obj[QStringLiteral("caloriesPerServing")] = e.caloriesPerServing;
        obj[QStringLiteral("proteinPerServing")] = e.proteinPerServing;
        arr.append(obj);
    }
    settings.setValue(QStringLiteral("logs/entriesJson"), QJsonDocument(arr).toJson(QJsonDocument::Compact));
}

void CalorieTrackerModel::setSelectedDateKey(const QString &isoDate) {
    const QDate parsed = QDate::fromString(isoDate, Qt::ISODate);
    if (!parsed.isValid() || parsed == m_selectedDate) return;
    m_selectedDate = parsed;
    m_viewYear = parsed.year();
    m_viewMonth = parsed.month();
    emit dataChanged();
}

QString CalorieTrackerModel::selectedDateLabel() const {
    const QDate today = QDate::currentDate();
    if (m_selectedDate == today) return QStringLiteral("Today");
    if (m_selectedDate == today.addDays(-1)) return QStringLiteral("Yesterday");
    return QLocale::c().toString(m_selectedDate, QStringLiteral("ddd, MMM d"));
}

int CalorieTrackerModel::selectedDayCalories() const {
    const QString key = selectedDateKey();
    int total = 0;
    for (const auto &e : m_entries) {
        if (e.dateKey == key) {
            total += static_cast<int>(std::round(e.caloriesPerServing * e.servings));
        }
    }
    return total;
}

double CalorieTrackerModel::selectedDayProtein() const {
    const QString key = selectedDateKey();
    double total = 0.0;
    for (const auto &e : m_entries) {
        if (e.dateKey == key) {
            total += e.proteinPerServing * e.servings;
        }
    }
    return std::round(total * 10.0) / 10.0;
}

QVariantList CalorieTrackerModel::selectedDayEntries() const {
    const QString key = selectedDateKey();
    QVariantList list;
    for (const auto &e : m_entries) {
        if (e.dateKey != key) continue;
        QVariantMap map;
        map[QStringLiteral("id")] = e.id;
        map[QStringLiteral("name")] = e.name;
        map[QStringLiteral("category")] = e.category;
        map[QStringLiteral("mealType")] = e.mealType;
        map[QStringLiteral("servingLabel")] = e.servingLabel;
        map[QStringLiteral("servings")] = e.servings;
        map[QStringLiteral("calories")] = static_cast<int>(std::round(e.caloriesPerServing * e.servings));
        map[QStringLiteral("protein")] = std::round(e.proteinPerServing * e.servings * 10.0) / 10.0;
        list.append(map);
    }
    return list;
}

QVariantList CalorieTrackerModel::catalogItems() const {
    const QString q = m_searchQuery.trimmed().toLower();
    QVariantList list;
    for (const auto &item : m_catalog) {
        if (m_categoryFilter != QLatin1String("all") && item.category != m_categoryFilter) {
            continue;
        }
        if (!q.isEmpty() && !item.name.toLower().contains(q) && !item.category.toLower().contains(q)) {
            continue;
        }
        QVariantMap map;
        map[QStringLiteral("id")] = item.id;
        map[QStringLiteral("name")] = item.name;
        map[QStringLiteral("category")] = item.category;
        map[QStringLiteral("servingLabel")] = item.servingLabel;
        map[QStringLiteral("calories")] = item.calories;
        map[QStringLiteral("protein")] = item.protein;
        list.append(map);
    }
    return list;
}

void CalorieTrackerModel::setCategoryFilter(const QString &category) {
    if (m_categoryFilter == category) return;
    m_categoryFilter = category;
    emit catalogFilterChanged();
}

void CalorieTrackerModel::setSearchQuery(const QString &query) {
    if (m_searchQuery == query) return;
    m_searchQuery = query;
    emit catalogFilterChanged();
}

QString CalorieTrackerModel::historyMonthTitle() const {
    return QLocale::c().toString(QDate(m_viewYear, m_viewMonth, 1), QStringLiteral("MMMM yyyy"));
}

QVariantList CalorieTrackerModel::monthCalendarCells() const {
    const QDate first(m_viewYear, m_viewMonth, 1);
    const int startDow = first.dayOfWeek() % 7; // Sunday = 0
    const int daysInMonth = first.daysInMonth();
    const int slotsCount = (startDow + daysInMonth <= 35) ? 35 : 42;
    const QDate today = QDate::currentDate();

    QVariantList cells;
    for (int i = 0; i < slotsCount; ++i) {
        const QDate d = first.addDays(i - startDow);
        const QString key = d.toString(Qt::ISODate);
        int cals = 0;
        double pro = 0.0;
        for (const auto &e : m_entries) {
            if (e.dateKey == key) {
                cals += static_cast<int>(std::round(e.caloriesPerServing * e.servings));
                pro += e.proteinPerServing * e.servings;
            }
        }
        QVariantMap cell;
        cell[QStringLiteral("dateKey")] = key;
        cell[QStringLiteral("dayNumber")] = d.day();
        cell[QStringLiteral("inCurrentMonth")] = (d.month() == m_viewMonth);
        cell[QStringLiteral("isToday")] = (d == today);
        cell[QStringLiteral("calories")] = cals;
        cell[QStringLiteral("protein")] = std::round(pro * 10.0) / 10.0;
        cell[QStringLiteral("calorieRatio")] = std::clamp(static_cast<double>(cals) / std::max(1, m_calorieGoal), 0.0, 1.0);
        cell[QStringLiteral("proteinRatio")] = std::clamp(pro / std::max(1, m_proteinGoal), 0.0, 1.0);
        cell[QStringLiteral("overCalories")] = (cals > m_calorieGoal);
        cells.append(cell);
    }
    return cells;
}

void CalorieTrackerModel::shiftDay(int deltaDays) {
    m_selectedDate = m_selectedDate.addDays(deltaDays);
    m_viewYear = m_selectedDate.year();
    m_viewMonth = m_selectedDate.month();
    emit dataChanged();
}

void CalorieTrackerModel::shiftMonth(int deltaMonths) {
    const QDate moved = QDate(m_viewYear, m_viewMonth, 1).addMonths(deltaMonths);
    m_viewYear = moved.year();
    m_viewMonth = moved.month();
    emit dataChanged();
}

void CalorieTrackerModel::addFood(const QString &foodId, const QString &mealType, double servings) {
    for (const auto &item : m_catalog) {
        if (item.id == foodId) {
            if (m_demoMode) {
                m_entries.clear();
                m_demoMode = false;
            }
            m_hasLoggedFirstMeal = true;

            LoggedEntry e;
            e.id = QUuid::createUuid().toString(QUuid::WithoutBraces);
            e.dateKey = selectedDateKey();
            e.foodId = item.id;
            e.name = item.name;
            e.category = item.category;
            e.mealType = mealType;
            e.servingLabel = item.servingLabel;
            e.servings = std::max(0.25, servings);
            e.caloriesPerServing = item.calories;
            e.proteinPerServing = item.protein;
            m_entries.insert(m_entries.begin(), e);
            save();
            emit dataChanged();
            return;
        }
    }
}

void CalorieTrackerModel::addCustomFood(const QString &name, int calories, double protein, const QString &mealType) {
    const QString trimmed = name.trimmed();
    if (trimmed.isEmpty() || calories < 0 || protein < 0.0) return;

    if (m_demoMode) {
        m_entries.clear();
        m_demoMode = false;
    }
    m_hasLoggedFirstMeal = true;

    LoggedEntry e;
    e.id = QUuid::createUuid().toString(QUuid::WithoutBraces);
    e.dateKey = selectedDateKey();
    e.foodId = QStringLiteral("custom");
    e.name = trimmed;
    e.category = QStringLiteral("custom");
    e.mealType = mealType;
    e.servingLabel = QStringLiteral("1 serving");
    e.servings = 1.0;
    e.caloriesPerServing = calories;
    e.proteinPerServing = protein;
    m_entries.insert(m_entries.begin(), e);
    save();
    emit dataChanged();
}

void CalorieTrackerModel::removeEntry(const QString &entryId) {
    auto it = std::remove_if(m_entries.begin(), m_entries.end(), [&](const LoggedEntry &e) {
        return e.id == entryId;
    });
    if (it != m_entries.end()) {
        m_entries.erase(it, m_entries.end());
        save();
        emit dataChanged();
    }
}

void CalorieTrackerModel::setGoals(int calorieGoal, int proteinGoal) {
    m_calorieGoal = std::clamp(calorieGoal, 800, 8000);
    m_proteinGoal = std::clamp(proteinGoal, 20, 400);
    save();
    emit dataChanged();
}

void CalorieTrackerModel::disableDemo() {
    m_demoMode = false;
    m_entries.clear();
    save();
    emit dataChanged();
}

void CalorieTrackerModel::enableDemo() {
    m_demoMode = true;
    seedSampleMonth();
    save();
    emit dataChanged();
}

} // namespace calorielink
