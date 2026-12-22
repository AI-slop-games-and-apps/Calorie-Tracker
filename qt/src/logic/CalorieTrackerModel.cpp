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

QString CalorieTrackerModel::categoryDisplayLabel(const QString &category) {
    if (category == QLatin1String("south-indian")) return QStringLiteral("South Indian");
    if (category == QLatin1String("fast-food")) return QStringLiteral("Fast Food");
    if (category == QLatin1String("drinks")) return QStringLiteral("Drinks & Sodas");
    if (category == QLatin1String("staples")) return QStringLiteral("Everyday Staples");
    return QStringLiteral("Custom");
}

QString CalorieTrackerModel::formatReadableDate(const QDate &date) {
    const QDate today = QDate::currentDate();
    if (date == today) return QStringLiteral("Today");
    if (date == today.addDays(-1)) return QStringLiteral("Yesterday");
    return QLocale::c().toString(date, QStringLiteral("ddd, MMM d"));
}

void CalorieTrackerModel::initCatalog() {
    m_catalog = {
        // --- South Indian (22 items) ---
        {QStringLiteral("si-idli"), QStringLiteral("Steamed Idli (2 pcs)"), QString(), QStringLiteral("south-indian"), QStringLiteral("2 pieces (120g)"), 146, 4.8, 29.0, 0.6, QStringLiteral("breakfast tiffin rice steamed"), false},
        {QStringLiteral("si-masala-dosa"), QStringLiteral("Masala Dosa"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 dosa with potato masala"), 385, 8.6, 56.0, 14.0, QStringLiteral("breakfast tiffin crispy crepe"), false},
        {QStringLiteral("si-plain-dosa"), QStringLiteral("Plain Dosa"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 medium dosa"), 168, 4.2, 28.0, 4.5, QStringLiteral("breakfast tiffin light"), false},
        {QStringLiteral("si-ghee-roast"), QStringLiteral("Ghee Roast Dosa"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 crispy roast dosa"), 310, 5.5, 38.0, 15.0, QStringLiteral("breakfast dinner ghee"), false},
        {QStringLiteral("si-medu-vada"), QStringLiteral("Medu Vada (2 pcs)"), QString(), QStringLiteral("south-indian"), QStringLiteral("2 crispy vadas"), 294, 8.4, 30.0, 15.5, QStringLiteral("breakfast snack urad dal"), false},
        {QStringLiteral("si-sambar"), QStringLiteral("Tiffin Sambar"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 bowl (180ml)"), 115, 5.2, 17.0, 2.8, QStringLiteral("lentil dal side"), false},
        {QStringLiteral("si-coconut-chutney"), QStringLiteral("Coconut Chutney"), QString(), QStringLiteral("south-indian"), QStringLiteral("2 tbsp (45g)"), 88, 1.8, 4.5, 7.4, QStringLiteral("side tiffin"), false},
        {QStringLiteral("si-ven-pongal"), QStringLiteral("Ven Pongal"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 bowl (220g)"), 340, 9.4, 46.0, 13.0, QStringLiteral("breakfast ghee moong dal"), false},
        {QStringLiteral("si-rava-upma"), QStringLiteral("Rava Upma"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 bowl (200g)"), 250, 6.2, 38.0, 8.0, QStringLiteral("breakfast semolina"), false},
        {QStringLiteral("si-appam"), QStringLiteral("Appam (2 pcs)"), QString(), QStringLiteral("south-indian"), QStringLiteral("2 hoppers (130g)"), 220, 4.4, 42.0, 3.5, QStringLiteral("kerala breakfast dinner"), false},
        {QStringLiteral("si-puttu-kadala"), QStringLiteral("Puttu & Kadala Curry"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 cylinder + 1 cup curry"), 445, 14.5, 68.0, 12.5, QStringLiteral("kerala chickpea high-fiber"), false},
        {QStringLiteral("si-malabar-parotta"), QStringLiteral("Malabar Parotta (2 pcs)"), QString(), QStringLiteral("south-indian"), QStringLiteral("2 flaky parottas"), 460, 9.2, 64.0, 18.5, QStringLiteral("kerala tamil dinner"), false},
        {QStringLiteral("si-chicken-biryani"), QStringLiteral("South Indian Chicken Biryani"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 plate (350g)"), 560, 28.0, 62.0, 21.0, QStringLiteral("hyderabadi ambur lunch dinner high-protein"), false},
        {QStringLiteral("si-curd-rice"), QStringLiteral("Curd Rice (Thayir Sadam)"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 bowl (250g)"), 275, 8.5, 44.0, 6.8, QStringLiteral("lunch yogurt comfort"), false},
        {QStringLiteral("si-lemon-rice"), QStringLiteral("Lemon Rice (Chitranna)"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 bowl (230g)"), 325, 6.4, 52.0, 10.2, QStringLiteral("lunch peanuts"), false},
        {QStringLiteral("si-bisi-bele-bath"), QStringLiteral("Bisi Bele Bath"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 bowl (280g)"), 370, 11.2, 54.0, 12.0, QStringLiteral("karnataka lunch lentil"), false},
        {QStringLiteral("si-pesarattu"), QStringLiteral("Pesarattu (Green Moong Dosa)"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 large dosa"), 215, 11.8, 29.0, 5.4, QStringLiteral("andhra high-protein breakfast"), false},
        {QStringLiteral("si-onion-uttapam"), QStringLiteral("Onion Uttapam"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 thick uttapam"), 255, 6.5, 41.0, 7.2, QStringLiteral("breakfast dinner"), false},
        {QStringLiteral("si-kerala-egg-roast"), QStringLiteral("Kerala Egg Roast (2 eggs)"), QString(), QStringLiteral("south-indian"), QStringLiteral("2 eggs with spiced onion gravy"), 265, 14.2, 12.0, 18.0, QStringLiteral("kerala high-protein side"), false},
        {QStringLiteral("si-chettinad-chicken"), QStringLiteral("Chettinad Chicken Curry"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 bowl (200g)"), 320, 27.0, 9.0, 19.5, QStringLiteral("tamil high-protein lunch dinner"), false},
        {QStringLiteral("si-fish-curry"), QStringLiteral("Kerala Fish Curry (Meen Curry)"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 bowl (180g)"), 240, 24.0, 6.0, 13.0, QStringLiteral("seafood high-protein lunch"), false},
        {QStringLiteral("si-filter-coffee"), QStringLiteral("South Indian Filter Coffee"), QString(), QStringLiteral("south-indian"), QStringLiteral("1 tumbler (150ml, with milk & sugar)"), 92, 3.1, 12.0, 3.4, QStringLiteral("beverage morning kaapi"), false},

        // --- Fast Food (12 items: KFC & popular chains) ---
        {QStringLiteral("ff-kfc-zinger"), QStringLiteral("KFC Zinger Burger"), QStringLiteral("KFC"), QStringLiteral("fast-food"), QStringLiteral("1 burger (195g)"), 490, 24.0, 45.0, 23.0, QStringLiteral("kfc chicken burger fried"), false},
        {QStringLiteral("ff-kfc-hc-1pc"), QStringLiteral("KFC Hot & Crispy Chicken (1 pc)"), QStringLiteral("KFC"), QStringLiteral("fast-food"), QStringLiteral("1 piece (115g)"), 320, 21.0, 11.0, 21.0, QStringLiteral("kfc fried chicken high-protein"), false},
        {QStringLiteral("ff-kfc-hc-2pc"), QStringLiteral("KFC Hot & Crispy Chicken (2 pcs)"), QStringLiteral("KFC"), QStringLiteral("fast-food"), QStringLiteral("2 pieces (230g)"), 640, 42.0, 22.0, 42.0, QStringLiteral("kfc fried chicken high-protein"), false},
        {QStringLiteral("ff-kfc-popcorn"), QStringLiteral("KFC Popcorn Chicken (Regular)"), QStringLiteral("KFC"), QStringLiteral("fast-food"), QStringLiteral("1 regular box (110g)"), 360, 19.0, 22.0, 22.0, QStringLiteral("kfc snack chicken"), false},
        {QStringLiteral("ff-kfc-wings"), QStringLiteral("KFC Hot Wings (4 pcs)"), QStringLiteral("KFC"), QStringLiteral("fast-food"), QStringLiteral("4 wings"), 345, 20.0, 14.0, 23.0, QStringLiteral("kfc wings chicken"), false},
        {QStringLiteral("ff-kfc-rice-bowlz"), QStringLiteral("KFC Classic Chicken Rice Bowlz"), QStringLiteral("KFC"), QStringLiteral("fast-food"), QStringLiteral("1 bowl (310g)"), 525, 22.0, 66.0, 19.0, QStringLiteral("kfc rice lunch"), false},
        {QStringLiteral("ff-kfc-fries"), QStringLiteral("KFC French Fries (Medium)"), QStringLiteral("KFC"), QStringLiteral("fast-food"), QStringLiteral("1 medium pack (115g)"), 330, 4.5, 43.0, 15.5, QStringLiteral("kfc fries potato side"), false},
        {QStringLiteral("ff-mcchicken"), QStringLiteral("Crispy Chicken Burger"), QStringLiteral("Fast Food"), QStringLiteral("fast-food"), QStringLiteral("1 burger"), 400, 15.0, 40.0, 20.0, QStringLiteral("burger chicken"), false},
        {QStringLiteral("ff-margherita-pizza"), QStringLiteral("Margherita Cheese Pizza (2 Slices)"), QStringLiteral("Pizza"), QStringLiteral("fast-food"), QStringLiteral("2 medium slices"), 440, 18.0, 54.0, 16.5, QStringLiteral("pizza cheese veg"), false},
        {QStringLiteral("ff-pepperoni-pizza"), QStringLiteral("Chicken Pepperoni Pizza (2 Slices)"), QStringLiteral("Pizza"), QStringLiteral("fast-food"), QStringLiteral("2 medium slices"), 520, 23.0, 52.0, 24.0, QStringLiteral("pizza chicken"), false},
        {QStringLiteral("ff-shawarma"), QStringLiteral("Chicken Shawarma Roll"), QStringLiteral("Street / Fast Food"), QStringLiteral("fast-food"), QStringLiteral("1 regular roll"), 430, 26.0, 38.0, 19.0, QStringLiteral("wrap high-protein dinner"), false},
        {QStringLiteral("ff-chicken-nuggets"), QStringLiteral("Chicken Nuggets (6 pcs)"), QStringLiteral("Fast Food"), QStringLiteral("fast-food"), QStringLiteral("6 nuggets"), 270, 15.0, 16.0, 16.0, QStringLiteral("snack chicken"), false},

        // --- Soft Drinks & Beverages (11 items: Coca-Cola, Pepsi, etc.) ---
        {QStringLiteral("dr-coca-cola-can"), QStringLiteral("Coca-Cola Original (330ml Can)"), QStringLiteral("Coca-Cola"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 139, 0.0, 35.0, 0.0, QStringLiteral("coke soda cola soft drink"), false},
        {QStringLiteral("dr-coca-cola-500"), QStringLiteral("Coca-Cola Original (500ml Bottle)"), QStringLiteral("Coca-Cola"), QStringLiteral("drinks"), QStringLiteral("1 bottle (500ml)"), 210, 0.0, 53.0, 0.0, QStringLiteral("coke soda cola soft drink"), false},
        {QStringLiteral("dr-coca-cola-zero"), QStringLiteral("Coca-Cola Zero Sugar (330ml Can)"), QStringLiteral("Coca-Cola"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 1, 0.0, 0.0, 0.0, QStringLiteral("coke diet zero soda"), false},
        {QStringLiteral("dr-pepsi-can"), QStringLiteral("Pepsi Regular (330ml Can)"), QStringLiteral("Pepsi"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 142, 0.0, 36.0, 0.0, QStringLiteral("pepsi soda cola soft drink"), false},
        {QStringLiteral("dr-pepsi-500"), QStringLiteral("Pepsi Regular (500ml Bottle)"), QStringLiteral("Pepsi"), QStringLiteral("drinks"), QStringLiteral("1 bottle (500ml)"), 215, 0.0, 55.0, 0.0, QStringLiteral("pepsi soda cola soft drink"), false},
        {QStringLiteral("dr-pepsi-black"), QStringLiteral("Pepsi Black Zero Sugar (330ml Can)"), QStringLiteral("Pepsi"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 0, 0.0, 0.0, 0.0, QStringLiteral("pepsi diet zero soda"), false},
        {QStringLiteral("dr-sprite-can"), QStringLiteral("Sprite Lemon-Lime (330ml Can)"), QStringLiteral("Sprite"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 132, 0.0, 33.0, 0.0, QStringLiteral("soda soft drink lemon"), false},
        {QStringLiteral("dr-mountain-dew"), QStringLiteral("Mountain Dew (330ml Can)"), QStringLiteral("PepsiCo"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 158, 0.0, 40.0, 0.0, QStringLiteral("soda citrus pepsi"), false},
        {QStringLiteral("dr-thums-up"), QStringLiteral("Thums Up (330ml Can)"), QStringLiteral("Coca-Cola"), QStringLiteral("drinks"), QStringLiteral("1 can (330ml)"), 132, 0.0, 33.0, 0.0, QStringLiteral("cola soda indian"), false},
        {QStringLiteral("dr-whey-shake"), QStringLiteral("Whey Protein Shake (1 Scoop)"), QString(), QStringLiteral("drinks"), QStringLiteral("1 scoop in water (300ml)"), 120, 24.0, 3.0, 1.5, QStringLiteral("protein gym post-workout"), false},
        {QStringLiteral("dr-buttermilk"), QStringLiteral("Spiced Buttermilk (Neer Mor)"), QString(), QStringLiteral("drinks"), QStringLiteral("1 glass (250ml)"), 58, 3.4, 5.5, 2.2, QStringLiteral("south indian cooling yogurt"), false},

        // --- Everyday Staples (7 items) ---
        {QStringLiteral("st-boiled-eggs"), QStringLiteral("Boiled Eggs (2 large)"), QString(), QStringLiteral("staples"), QStringLiteral("2 whole eggs"), 155, 12.6, 1.1, 10.6, QStringLiteral("breakfast high-protein"), false},
        {QStringLiteral("st-grilled-chicken"), QStringLiteral("Grilled Chicken Breast (150g)"), QString(), QStringLiteral("staples"), QStringLiteral("150g cooked"), 248, 46.5, 0.0, 5.4, QStringLiteral("high-protein lean lunch dinner"), false},
        {QStringLiteral("st-steamed-rice"), QStringLiteral("Steamed White Rice (1 cup)"), QString(), QStringLiteral("staples"), QStringLiteral("1 cooked cup (160g)"), 205, 4.3, 45.0, 0.4, QStringLiteral("lunch dinner staple"), false},
        {QStringLiteral("st-chapati"), QStringLiteral("Whole Wheat Chapati (2 pcs)"), QString(), QStringLiteral("staples"), QStringLiteral("2 medium rotis"), 210, 6.4, 41.0, 2.4, QStringLiteral("dinner roti"), false},
        {QStringLiteral("st-greek-yogurt"), QStringLiteral("Greek Yogurt / Hung Curd"), QString(), QStringLiteral("staples"), QStringLiteral("1 cup (150g)"), 135, 14.5, 7.5, 4.8, QStringLiteral("snack high-protein"), false},
        {QStringLiteral("st-banana"), QStringLiteral("Banana (Medium)"), QString(), QStringLiteral("staples"), QStringLiteral("1 medium fruit (118g)"), 105, 1.3, 27.0, 0.4, QStringLiteral("fruit snack breakfast"), false},
        {QStringLiteral("st-paneer-tikka"), QStringLiteral("Grilled Paneer Cubes (100g)"), QString(), QStringLiteral("staples"), QStringLiteral("100g"), 265, 18.3, 3.4, 20.8, QStringLiteral("veg high-protein"), false},
    };
}

void CalorieTrackerModel::loadOrSeed() {
    QSettings settings;
    m_calorieGoal = std::clamp(settings.value(QStringLiteral("goals/calories"), 2200).toInt(), 800, 8000);
    m_proteinGoal = std::clamp(settings.value(QStringLiteral("goals/protein"), 120).toInt(), 20, 400);
    m_carbsGoal = std::clamp(settings.value(QStringLiteral("goals/carbs"), 260).toInt(), 20, 800);
    m_fatGoal = std::clamp(settings.value(QStringLiteral("goals/fat"), 68).toInt(), 15, 300);

    m_profile.age = std::clamp(settings.value(QStringLiteral("profile/age"), 28).toInt(), 13, 100);
    m_profile.heightCm = std::clamp(settings.value(QStringLiteral("profile/heightCm"), 174).toInt(), 120, 230);
    m_profile.weightKg = std::clamp(settings.value(QStringLiteral("profile/weightKg"), 74).toInt(), 35, 220);
    m_profile.sex = settings.value(QStringLiteral("profile/sex"), QStringLiteral("male")).toString();
    m_profile.activityLevel = settings.value(QStringLiteral("profile/activityLevel"), QStringLiteral("moderate")).toString();
    m_profile.fitnessGoal = settings.value(QStringLiteral("profile/fitnessGoal"), QStringLiteral("maintain")).toString();

    const QByteArray customRaw = settings.value(QStringLiteral("catalog/customFoodsJson")).toByteArray();
    if (!customRaw.isEmpty()) {
        const QJsonDocument customDoc = QJsonDocument::fromJson(customRaw);
        if (customDoc.isArray()) {
            m_customFoods.clear();
            for (const QJsonValue &val : customDoc.array()) {
                const QJsonObject obj = val.toObject();
                FoodCatalogItem item;
                item.id = obj.value(QStringLiteral("id")).toString();
                item.name = obj.value(QStringLiteral("name")).toString();
                item.brand = obj.value(QStringLiteral("brand")).toString();
                item.category = obj.value(QStringLiteral("category")).toString(QStringLiteral("custom"));
                item.servingLabel = obj.value(QStringLiteral("servingLabel")).toString(QStringLiteral("1 serving"));
                item.calories = obj.value(QStringLiteral("calories")).toInt();
                item.protein = obj.value(QStringLiteral("protein")).toDouble();
                item.carbs = obj.value(QStringLiteral("carbs")).toDouble();
                item.fat = obj.value(QStringLiteral("fat")).toDouble();
                item.tags = QStringLiteral("custom");
                item.isCustom = true;
                if (!item.id.isEmpty() && !item.name.isEmpty()) {
                    m_customFoods.push_back(item);
                }
            }
        }
    }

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
                e.carbsPerServing = obj.value(QStringLiteral("carbsPerServing")).toDouble();
                e.fatPerServing = obj.value(QStringLiteral("fatPerServing")).toDouble();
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
                e.carbsPerServing = item.carbs;
                e.fatPerServing = item.fat;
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
        const int pattern = d % 4;
        if (pattern == 0) {
            pushById(key, QStringLiteral("si-idli"), QStringLiteral("Breakfast"), 1.5);
            pushById(key, QStringLiteral("si-sambar"), QStringLiteral("Breakfast"), 1.0);
            pushById(key, QStringLiteral("si-chicken-biryani"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("dr-pepsi-can"), QStringLiteral("Snack"), 1.0);
            pushById(key, QStringLiteral("st-grilled-chicken"), QStringLiteral("Dinner"), 1.0);
            pushById(key, QStringLiteral("st-chapati"), QStringLiteral("Dinner"), 1.0);
        } else if (pattern == 1) {
            pushById(key, QStringLiteral("si-puttu-kadala"), QStringLiteral("Breakfast"), 1.0);
            pushById(key, QStringLiteral("ff-kfc-hc-2pc"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("ff-kfc-fries"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("dr-coca-cola-can"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("dr-whey-shake"), QStringLiteral("Snack"), 1.0);
            pushById(key, QStringLiteral("si-curd-rice"), QStringLiteral("Dinner"), 1.0);
        } else if (pattern == 2) {
            pushById(key, QStringLiteral("si-pesarattu"), QStringLiteral("Breakfast"), 2.0);
            pushById(key, QStringLiteral("st-boiled-eggs"), QStringLiteral("Breakfast"), 1.0);
            pushById(key, QStringLiteral("si-chettinad-chicken"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("st-steamed-rice"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("dr-pepsi-black"), QStringLiteral("Snack"), 1.0);
            pushById(key, QStringLiteral("st-paneer-tikka"), QStringLiteral("Dinner"), 1.0);
            pushById(key, QStringLiteral("st-chapati"), QStringLiteral("Dinner"), 1.0);
        } else {
            pushById(key, QStringLiteral("si-ven-pongal"), QStringLiteral("Breakfast"), 1.0);
            pushById(key, QStringLiteral("si-filter-coffee"), QStringLiteral("Breakfast"), 1.0);
            pushById(key, QStringLiteral("ff-shawarma"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("dr-coca-cola-zero"), QStringLiteral("Lunch"), 1.0);
            pushById(key, QStringLiteral("st-greek-yogurt"), QStringLiteral("Snack"), 1.0);
            pushById(key, QStringLiteral("si-fish-curry"), QStringLiteral("Dinner"), 1.0);
            pushById(key, QStringLiteral("si-appam"), QStringLiteral("Dinner"), 1.0);
        }
    }
}

void CalorieTrackerModel::save() const {
    QSettings settings;
    settings.setValue(QStringLiteral("goals/calories"), m_calorieGoal);
    settings.setValue(QStringLiteral("goals/protein"), m_proteinGoal);
    settings.setValue(QStringLiteral("goals/carbs"), m_carbsGoal);
    settings.setValue(QStringLiteral("goals/fat"), m_fatGoal);

    settings.setValue(QStringLiteral("profile/age"), m_profile.age);
    settings.setValue(QStringLiteral("profile/heightCm"), m_profile.heightCm);
    settings.setValue(QStringLiteral("profile/weightKg"), m_profile.weightKg);
    settings.setValue(QStringLiteral("profile/sex"), m_profile.sex);
    settings.setValue(QStringLiteral("profile/activityLevel"), m_profile.activityLevel);
    settings.setValue(QStringLiteral("profile/fitnessGoal"), m_profile.fitnessGoal);

    settings.setValue(QStringLiteral("demo/enabled"), m_demoMode);
    settings.setValue(QStringLiteral("demo/hasLoggedFirstMeal"), m_hasLoggedFirstMeal);

    QJsonArray customArr;
    for (const auto &item : m_customFoods) {
        QJsonObject obj;
        obj[QStringLiteral("id")] = item.id;
        obj[QStringLiteral("name")] = item.name;
        obj[QStringLiteral("brand")] = item.brand;
        obj[QStringLiteral("category")] = item.category;
        obj[QStringLiteral("servingLabel")] = item.servingLabel;
        obj[QStringLiteral("calories")] = item.calories;
        obj[QStringLiteral("protein")] = item.protein;
        obj[QStringLiteral("carbs")] = item.carbs;
        obj[QStringLiteral("fat")] = item.fat;
        customArr.append(obj);
    }
    settings.setValue(QStringLiteral("catalog/customFoodsJson"), QJsonDocument(customArr).toJson(QJsonDocument::Compact));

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
        obj[QStringLiteral("carbsPerServing")] = e.carbsPerServing;
        obj[QStringLiteral("fatPerServing")] = e.fatPerServing;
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
    return formatReadableDate(m_selectedDate);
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

double CalorieTrackerModel::selectedDayCarbs() const {
    const QString key = selectedDateKey();
    double total = 0.0;
    for (const auto &e : m_entries) {
        if (e.dateKey == key) {
            total += e.carbsPerServing * e.servings;
        }
    }
    return std::round(total * 10.0) / 10.0;
}

double CalorieTrackerModel::selectedDayFat() const {
    const QString key = selectedDateKey();
    double total = 0.0;
    for (const auto &e : m_entries) {
        if (e.dateKey == key) {
            total += e.fatPerServing * e.servings;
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
        map[QStringLiteral("categoryLabel")] = categoryDisplayLabel(e.category);
        map[QStringLiteral("mealType")] = e.mealType;
        map[QStringLiteral("servingLabel")] = e.servingLabel;
        map[QStringLiteral("servings")] = e.servings;
        map[QStringLiteral("calories")] = static_cast<int>(std::round(e.caloriesPerServing * e.servings));
        map[QStringLiteral("protein")] = std::round(e.proteinPerServing * e.servings * 10.0) / 10.0;
        map[QStringLiteral("carbs")] = std::round(e.carbsPerServing * e.servings * 10.0) / 10.0;
        map[QStringLiteral("fat")] = std::round(e.fatPerServing * e.servings * 10.0) / 10.0;
        list.append(map);
    }
    return list;
}

QVariantList CalorieTrackerModel::selectedDayMealBreakdown() const {
    const QString key = selectedDateKey();
    const QStringList meals = {
        QStringLiteral("Breakfast"),
        QStringLiteral("Lunch"),
        QStringLiteral("Dinner"),
        QStringLiteral("Snack")
    };
    QVariantList result;
    for (const QString &meal : meals) {
        int cals = 0;
        double pro = 0.0;
        int count = 0;
        for (const auto &e : m_entries) {
            if (e.dateKey == key && e.mealType == meal) {
                cals += static_cast<int>(std::round(e.caloriesPerServing * e.servings));
                pro += e.proteinPerServing * e.servings;
                count += 1;
            }
        }
        QVariantMap item;
        item[QStringLiteral("mealType")] = meal;
        item[QStringLiteral("label")] = meal;
        item[QStringLiteral("calories")] = cals;
        item[QStringLiteral("protein")] = std::round(pro * 10.0) / 10.0;
        item[QStringLiteral("count")] = count;
        result.append(item);
    }
    return result;
}

QVariantList CalorieTrackerModel::catalogItems() const {
    const QString q = m_searchQuery.trimmed().toLower();
    QVariantList list;

    auto appendMatching = [&](const std::vector<FoodCatalogItem> &source) {
        for (const auto &item : source) {
            if (m_categoryFilter != QLatin1String("all") && item.category != m_categoryFilter) {
                continue;
            }
            if (!q.isEmpty()) {
                const QString haystack = (
                    item.name + QLatin1Char(' ') +
                    item.brand + QLatin1Char(' ') +
                    item.category + QLatin1Char(' ') +
                    item.servingLabel + QLatin1Char(' ') +
                    item.tags
                ).toLower();
                if (!haystack.contains(q)) {
                    continue;
                }
            }
            QVariantMap map;
            map[QStringLiteral("id")] = item.id;
            map[QStringLiteral("name")] = item.name;
            map[QStringLiteral("brand")] = item.brand;
            map[QStringLiteral("category")] = item.category;
            map[QStringLiteral("categoryLabel")] = categoryDisplayLabel(item.category);
            map[QStringLiteral("servingLabel")] = item.servingLabel;
            map[QStringLiteral("calories")] = item.calories;
            map[QStringLiteral("protein")] = item.protein;
            map[QStringLiteral("carbs")] = item.carbs;
            map[QStringLiteral("fat")] = item.fat;
            list.append(map);
        }
    };

    appendMatching(m_customFoods);
    appendMatching(m_catalog);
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

bool CalorieTrackerModel::isViewingCurrentMonth() const {
    const QDate today = QDate::currentDate();
    return m_viewYear == today.year() && m_viewMonth == today.month();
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
        int entryCount = 0;
        for (const auto &e : m_entries) {
            if (e.dateKey == key) {
                cals += static_cast<int>(std::round(e.caloriesPerServing * e.servings));
                pro += e.proteinPerServing * e.servings;
                entryCount += 1;
            }
        }
        QVariantMap cell;
        cell[QStringLiteral("dateKey")] = key;
        cell[QStringLiteral("dayNumber")] = d.day();
        cell[QStringLiteral("inCurrentMonth")] = (d.month() == m_viewMonth);
        cell[QStringLiteral("isToday")] = (d == today);
        cell[QStringLiteral("entryCount")] = entryCount;
        cell[QStringLiteral("calories")] = cals;
        cell[QStringLiteral("protein")] = std::round(pro * 10.0) / 10.0;
        cell[QStringLiteral("calorieRatio")] = std::clamp(static_cast<double>(cals) / std::max(1, m_calorieGoal), 0.0, 1.0);
        cell[QStringLiteral("proteinRatio")] = std::clamp(pro / std::max(1, m_proteinGoal), 0.0, 1.0);
        cell[QStringLiteral("overCalories")] = (cals > m_calorieGoal);
        cells.append(cell);
    }
    return cells;
}

QVariantMap CalorieTrackerModel::monthSummary() const {
    const QDate first(m_viewYear, m_viewMonth, 1);
    const int daysInMonth = first.daysInMonth();
    int daysLogged = 0;
    int totalCalories = 0;
    double totalProtein = 0.0;
    int calorieGoalHitDays = 0;
    int proteinGoalHitDays = 0;

    for (int d = 1; d <= daysInMonth; ++d) {
        const QString key = QDate(m_viewYear, m_viewMonth, d).toString(Qt::ISODate);
        int cals = 0;
        double pro = 0.0;
        int count = 0;
        for (const auto &e : m_entries) {
            if (e.dateKey == key) {
                cals += static_cast<int>(std::round(e.caloriesPerServing * e.servings));
                pro += e.proteinPerServing * e.servings;
                count += 1;
            }
        }
        if (count > 0) {
            daysLogged += 1;
            totalCalories += cals;
            totalProtein += pro;
            if (cals >= m_calorieGoal * 0.8 && cals <= m_calorieGoal * 1.08) {
                calorieGoalHitDays += 1;
            }
            if (pro >= m_proteinGoal * 0.9) {
                proteinGoalHitDays += 1;
            }
        }
    }

    QVariantMap summary;
    summary[QStringLiteral("daysLogged")] = daysLogged;
    summary[QStringLiteral("avgCalories")] = daysLogged > 0 ? static_cast<int>(std::round(static_cast<double>(totalCalories) / daysLogged)) : 0;
    summary[QStringLiteral("avgProtein")] = daysLogged > 0 ? std::round((totalProtein / daysLogged) * 10.0) / 10.0 : 0.0;
    summary[QStringLiteral("calorieGoalHitDays")] = calorieGoalHitDays;
    summary[QStringLiteral("proteinGoalHitDays")] = proteinGoalHitDays;
    return summary;
}

QVariantMap CalorieTrackerModel::profile() const {
    QVariantMap p;
    p[QStringLiteral("age")] = m_profile.age;
    p[QStringLiteral("heightCm")] = m_profile.heightCm;
    p[QStringLiteral("weightKg")] = m_profile.weightKg;
    p[QStringLiteral("sex")] = m_profile.sex;
    p[QStringLiteral("activityLevel")] = m_profile.activityLevel;
    p[QStringLiteral("fitnessGoal")] = m_profile.fitnessGoal;
    return p;
}

QVariantMap CalorieTrackerModel::daySummaryForDate(const QString &dateKey) const {
    const QDate parsed = QDate::fromString(dateKey, Qt::ISODate);
    int cals = 0;
    double pro = 0.0;
    double carbs = 0.0;
    double fat = 0.0;
    QVariantList entries;

    for (const auto &e : m_entries) {
        if (e.dateKey != dateKey) continue;
        const int ec = static_cast<int>(std::round(e.caloriesPerServing * e.servings));
        const double ep = std::round(e.proteinPerServing * e.servings * 10.0) / 10.0;
        const double ecb = std::round(e.carbsPerServing * e.servings * 10.0) / 10.0;
        const double ef = std::round(e.fatPerServing * e.servings * 10.0) / 10.0;
        cals += ec;
        pro += ep;
        carbs += ecb;
        fat += ef;

        QVariantMap em;
        em[QStringLiteral("id")] = e.id;
        em[QStringLiteral("name")] = e.name;
        em[QStringLiteral("mealType")] = e.mealType;
        em[QStringLiteral("servings")] = e.servings;
        em[QStringLiteral("calories")] = ec;
        em[QStringLiteral("protein")] = ep;
        entries.append(em);
    }

    const double roundedPro = std::round(pro * 10.0) / 10.0;
    const double rawCalRatio = static_cast<double>(cals) / std::max(1, m_calorieGoal);
    const double rawProRatio = roundedPro / std::max(1, m_proteinGoal);

    QVariantMap map;
    map[QStringLiteral("dateKey")] = dateKey;
    map[QStringLiteral("dateLabel")] = parsed.isValid() ? formatReadableDate(parsed) : dateKey;
    map[QStringLiteral("calories")] = cals;
    map[QStringLiteral("protein")] = roundedPro;
    map[QStringLiteral("carbs")] = std::round(carbs * 10.0) / 10.0;
    map[QStringLiteral("fat")] = std::round(fat * 10.0) / 10.0;
    map[QStringLiteral("entryCount")] = entries.size();
    map[QStringLiteral("calorieRatio")] = std::clamp(rawCalRatio, 0.0, 1.0);
    map[QStringLiteral("proteinRatio")] = std::clamp(rawProRatio, 0.0, 1.0);
    map[QStringLiteral("caloriePercent")] = static_cast<int>(std::round(rawCalRatio * 100.0));
    map[QStringLiteral("proteinPercent")] = static_cast<int>(std::round(rawProRatio * 100.0));
    map[QStringLiteral("caloriesRemaining")] = m_calorieGoal - cals;
    map[QStringLiteral("proteinRemaining")] = std::round((m_proteinGoal - roundedPro) * 10.0) / 10.0;
    map[QStringLiteral("overCalories")] = (cals > m_calorieGoal);
    map[QStringLiteral("isProteinMet")] = (roundedPro >= m_proteinGoal);
    map[QStringLiteral("entries")] = entries;
    return map;
}

void CalorieTrackerModel::shiftDay(int deltaDays) {
    m_selectedDate = m_selectedDate.addDays(deltaDays);
    m_viewYear = m_selectedDate.year();
    m_viewMonth = m_selectedDate.month();
    emit dataChanged();
}

void CalorieTrackerModel::jumpToToday() {
    const QDate today = QDate::currentDate();
    m_selectedDate = today;
    m_viewYear = today.year();
    m_viewMonth = today.month();
    emit dataChanged();
}

void CalorieTrackerModel::shiftMonth(int deltaMonths) {
    const QDate moved = QDate(m_viewYear, m_viewMonth, 1).addMonths(deltaMonths);
    m_viewYear = moved.year();
    m_viewMonth = moved.month();
    emit dataChanged();
}

void CalorieTrackerModel::jumpCalendarToToday() {
    const QDate today = QDate::currentDate();
    m_viewYear = today.year();
    m_viewMonth = today.month();
    emit dataChanged();
}

void CalorieTrackerModel::addFood(const QString &foodId, const QString &mealType, double servings) {
    const FoodCatalogItem *found = nullptr;
    for (const auto &item : m_customFoods) {
        if (item.id == foodId) {
            found = &item;
            break;
        }
    }
    if (!found) {
        for (const auto &item : m_catalog) {
            if (item.id == foodId) {
                found = &item;
                break;
            }
        }
    }
    if (!found) return;

    if (m_demoMode) {
        m_entries.clear();
        m_demoMode = false;
    }
    m_hasLoggedFirstMeal = true;

    LoggedEntry e;
    e.id = QUuid::createUuid().toString(QUuid::WithoutBraces);
    e.dateKey = selectedDateKey();
    e.foodId = found->id;
    e.name = found->name;
    e.category = found->category;
    e.mealType = mealType;
    e.servingLabel = found->servingLabel;
    e.servings = std::max(0.25, servings);
    e.caloriesPerServing = found->calories;
    e.proteinPerServing = found->protein;
    e.carbsPerServing = found->carbs;
    e.fatPerServing = found->fat;
    m_entries.insert(m_entries.begin(), e);
    save();
    emit dataChanged();
}

void CalorieTrackerModel::addCustomFood(const QString &name, int calories, double protein, const QString &mealType) {
    addCustomFoodDetailed(name, QStringLiteral("1 serving"), calories, protein, 0.0, 0.0, mealType, false);
}

void CalorieTrackerModel::addCustomFoodDetailed(const QString &name,
                                                const QString &servingLabel,
                                                int calories,
                                                double protein,
                                                double carbs,
                                                double fat,
                                                const QString &mealType,
                                                bool saveToCatalog) {
    const QString trimmed = name.trimmed();
    if (trimmed.isEmpty() || calories < 0 || protein < 0.0) return;

    const QString cleanServing = servingLabel.trimmed().isEmpty() ? QStringLiteral("1 serving") : servingLabel.trimmed();
    const double safeCarbs = std::max(0.0, carbs);
    const double safeFat = std::max(0.0, fat);

    if (m_demoMode) {
        m_entries.clear();
        m_demoMode = false;
    }
    m_hasLoggedFirstMeal = true;

    QString foodId = QStringLiteral("custom");
    if (saveToCatalog) {
        FoodCatalogItem custom;
        custom.id = QStringLiteral("custom-") + QUuid::createUuid().toString(QUuid::WithoutBraces);
        custom.name = trimmed;
        custom.category = QStringLiteral("custom");
        custom.servingLabel = cleanServing;
        custom.calories = calories;
        custom.protein = protein;
        custom.carbs = safeCarbs;
        custom.fat = safeFat;
        custom.tags = QStringLiteral("custom");
        custom.isCustom = true;
        foodId = custom.id;
        m_customFoods.insert(m_customFoods.begin(), custom);
    }

    LoggedEntry e;
    e.id = QUuid::createUuid().toString(QUuid::WithoutBraces);
    e.dateKey = selectedDateKey();
    e.foodId = foodId;
    e.name = trimmed;
    e.category = QStringLiteral("custom");
    e.mealType = mealType;
    e.servingLabel = cleanServing;
    e.servings = 1.0;
    e.caloriesPerServing = calories;
    e.proteinPerServing = protein;
    e.carbsPerServing = safeCarbs;
    e.fatPerServing = safeFat;
    m_entries.insert(m_entries.begin(), e);
    save();
    emit dataChanged();
    if (saveToCatalog) {
        emit catalogFilterChanged();
    }
}

void CalorieTrackerModel::updateEntryServings(const QString &entryId, double nextServings) {
    if (nextServings <= 0.05) {
        removeEntry(entryId);
        return;
    }
    for (auto &e : m_entries) {
        if (e.id == entryId) {
            e.servings = std::round(std::max(0.25, nextServings) * 100.0) / 100.0;
            save();
            emit dataChanged();
            return;
        }
    }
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

void CalorieTrackerModel::setGoalsAndProfile(int calorieGoal,
                                             int proteinGoal,
                                             int carbsGoal,
                                             int fatGoal,
                                             int age,
                                             int heightCm,
                                             int weightKg,
                                             const QString &sex,
                                             const QString &activityLevel,
                                             const QString &fitnessGoal) {
    m_calorieGoal = std::clamp(calorieGoal, 800, 8000);
    m_proteinGoal = std::clamp(proteinGoal, 20, 400);
    m_carbsGoal = std::clamp(carbsGoal, 20, 800);
    m_fatGoal = std::clamp(fatGoal, 15, 300);

    m_profile.age = std::clamp(age, 13, 100);
    m_profile.heightCm = std::clamp(heightCm, 120, 230);
    m_profile.weightKg = std::clamp(weightKg, 35, 220);
    m_profile.sex = (sex == QLatin1String("female")) ? QStringLiteral("female") : QStringLiteral("male");
    m_profile.activityLevel = activityLevel;
    m_profile.fitnessGoal = fitnessGoal;
    save();
    emit dataChanged();
}

QVariantMap CalorieTrackerModel::calculateRecommendedGoals(int age,
                                                           int heightCm,
                                                           int weightKg,
                                                           const QString &sex,
                                                           const QString &activityLevel,
                                                           const QString &fitnessGoal) const {
    const double bmr = (sex == QLatin1String("female"))
        ? (10.0 * weightKg + 6.25 * heightCm - 5.0 * age - 161.0)
        : (10.0 * weightKg + 6.25 * heightCm - 5.0 * age + 5.0);

    double multiplier = 1.55;
    if (activityLevel == QLatin1String("sedentary")) multiplier = 1.2;
    else if (activityLevel == QLatin1String("light")) multiplier = 1.375;
    else if (activityLevel == QLatin1String("active")) multiplier = 1.725;

    double adjustment = 0.0;
    double proteinPerKg = 1.5;
    if (fitnessGoal == QLatin1String("lose")) {
        adjustment = -400.0;
        proteinPerKg = 1.8;
    } else if (fitnessGoal == QLatin1String("gain")) {
        adjustment = 300.0;
        proteinPerKg = 1.9;
    }

    const double tdee = bmr * multiplier;
    const int calorieGoal = std::max(1200, static_cast<int>(std::round((tdee + adjustment) / 10.0)) * 10);
    const int proteinGoal = std::max(45, static_cast<int>(std::round(weightKg * proteinPerKg)));
    const int fatGoal = std::max(35, static_cast<int>(std::round((calorieGoal * 0.27) / 9.0)));
    const double remainingCals = std::max(0.0, static_cast<double>(calorieGoal - proteinGoal * 4 - fatGoal * 9));
    const int carbsGoal = std::max(50, static_cast<int>(std::round(remainingCals / 4.0)));

    QVariantMap rec;
    rec[QStringLiteral("calorieGoal")] = calorieGoal;
    rec[QStringLiteral("proteinGoal")] = proteinGoal;
    rec[QStringLiteral("carbsGoal")] = carbsGoal;
    rec[QStringLiteral("fatGoal")] = fatGoal;
    return rec;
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
