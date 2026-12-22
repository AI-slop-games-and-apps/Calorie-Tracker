import type { FoodEntry, MealType, UserGoals, UserProfile } from '../types/nutrition';
import { FOOD_CATALOG } from './foodCatalog';
import { formatDateKey } from '../utils/nutrition';

export const DEFAULT_PROFILE: UserProfile = {
  age: 26,
  sex: 'male',
  heightCm: 174,
  weightKg: 72,
  activityLevel: 'moderate',
  fitnessGoal: 'maintain',
};

export const DEFAULT_GOALS: UserGoals = {
  calorieGoal: 2200,
  proteinGoal: 120,
  carbsGoal: 260,
  fatGoal: 68,
};

function makeEntry(
  date: string,
  foodId: string,
  mealType: MealType,
  servings = 1,
  index = 0
): FoodEntry {
  const item = FOOD_CATALOG.find((f) => f.id === foodId)!;
  return {
    id: `seed-${date}-${foodId}-${index}`,
    date,
    foodId: item.id,
    name: item.name,
    brand: item.brand,
    category: item.category,
    mealType,
    servingLabel: item.servingLabel,
    servings,
    caloriesPerServing: item.calories,
    proteinPerServing: item.protein,
    carbsPerServing: item.carbs,
    fatPerServing: item.fat,
    createdAt: `${date}T${mealType === 'breakfast' ? '08:30' : mealType === 'lunch' ? '13:15' : mealType === 'snack' ? '17:10' : '20:30'}:00.000Z`,
  };
}

/**
 * Generates deterministic, realistic South Indian + KFC/Coca-Cola/Pepsi meal history
 * across the current month up through today so both the Home Overview and Monthly
 * History calendar demonstrate rich calorie & protein ring progress immediately.
 */
export function buildSeedEntries(referenceDate: Date = new Date()): FoodEntry[] {
  const year = referenceDate.getFullYear();
  const month = referenceDate.getMonth();
  const todayDay = referenceDate.getDate();

  const patterns: Array<Array<[string, MealType, number]>> = [
    // Day pattern A: Balanced South Indian + High Protein
    [
      ['si-idli', 'breakfast', 1.5],
      ['si-sambar', 'breakfast', 1],
      ['si-filter-coffee', 'breakfast', 1],
      ['si-chicken-biryani', 'lunch', 1],
      ['dr-whey-shake', 'snack', 1],
      ['si-chettinad-chicken', 'dinner', 1],
      ['st-chapati', 'dinner', 1],
    ],
    // Day pattern B: Masala Dosa + KFC Zinger + Coca-Cola
    [
      ['si-masala-dosa', 'breakfast', 1],
      ['si-coconut-chutney', 'breakfast', 1],
      ['ff-kfc-zinger', 'lunch', 1],
      ['ff-kfc-fries', 'lunch', 1],
      ['dr-coca-cola-can', 'lunch', 1],
      ['dr-whey-shake', 'snack', 1],
      ['st-grilled-chicken', 'dinner', 1],
      ['si-curd-rice', 'dinner', 1],
    ],
    // Day pattern C: Kerala Puttu + Fish Curry + Pepsi
    [
      ['si-puttu-kadala', 'breakfast', 1],
      ['st-boiled-eggs', 'breakfast', 1],
      ['si-fish-curry', 'lunch', 1],
      ['st-steamed-rice', 'lunch', 1.5],
      ['dr-pepsi-can', 'snack', 1],
      ['ff-kfc-hc-2pc', 'dinner', 1],
    ],
    // Day pattern D: Light South Indian Veg Day
    [
      ['si-ven-pongal', 'breakfast', 1],
      ['si-medu-vada', 'breakfast', 0.5],
      ['si-bisi-bele-bath', 'lunch', 1],
      ['st-greek-yogurt', 'snack', 1],
      ['si-pesarattu', 'dinner', 2],
      ['si-sambar', 'dinner', 1],
    ],
    // Day pattern E: High Calorie Cheat Day (KFC + Pizza + Coke)
    [
      ['si-ghee-roast', 'breakfast', 1],
      ['si-filter-coffee', 'breakfast', 1],
      ['ff-kfc-rice-bowlz', 'lunch', 1],
      ['ff-kfc-wings', 'lunch', 1],
      ['ff-kfc-fries', 'lunch', 1],
      ['dr-coca-cola-500', 'lunch', 1],
      ['ff-pepperoni-pizza', 'dinner', 1],
      ['dr-pepsi-black', 'dinner', 1],
    ],
    // Day pattern F: Lean High-Protein Day
    [
      ['st-boiled-eggs', 'breakfast', 1.5],
      ['si-rava-upma', 'breakfast', 1],
      ['st-grilled-chicken', 'lunch', 1.5],
      ['si-lemon-rice', 'lunch', 1],
      ['dr-whey-shake', 'snack', 1],
      ['si-appam', 'dinner', 1],
      ['si-kerala-egg-roast', 'dinner', 1],
    ],
  ];

  const entries: FoodEntry[] = [];

  // Populate past days in the current month (skipping a couple days realistically)
  for (let day = 1; day < todayDay; day++) {
    if (day % 6 === 0) continue; // leave realistic unlogged gap days
    const dateKey = formatDateKey(new Date(year, month, day));
    const pattern = patterns[day % patterns.length];
    pattern.forEach(([foodId, mealType, servings], idx) => {
      entries.push(makeEntry(dateKey, foodId, mealType, servings, idx));
    });
  }

  // Today: realistic in-progress day (breakfast + lunch + snack so user has room to add dinner)
  const todayKey = formatDateKey(new Date(year, month, todayDay));
  const todayItems: Array<[string, MealType, number]> = [
    ['si-masala-dosa', 'breakfast', 1],
    ['si-sambar', 'breakfast', 1],
    ['si-filter-coffee', 'breakfast', 1],
    ['ff-kfc-zinger', 'lunch', 1],
    ['dr-coca-cola-can', 'lunch', 1],
    ['dr-whey-shake', 'snack', 1],
  ];
  todayItems.forEach(([foodId, mealType, servings], idx) => {
    entries.push(makeEntry(todayKey, foodId, mealType, servings, idx));
  });

  return entries;
}
