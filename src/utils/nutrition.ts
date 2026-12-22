import type {
  ActivityLevel,
  FitnessGoal,
  FoodCategory,
  FoodEntry,
  FoodItem,
  MealType,
  UserGoals,
  UserProfile,
} from '../types/nutrition';

export interface DailyTotals {
  calories: number;
  protein: number;
  carbs: number;
  fat: number;
  entryCount: number;
}

export interface RingMetrics {
  calorieRatio: number; // clamped 0..1 for SVG arc
  proteinRatio: number; // clamped 0..1 for SVG arc
  caloriePercent: number; // raw integer percent (may exceed 100)
  proteinPercent: number; // raw integer percent (may exceed 100)
  caloriesRemaining: number; // negative when over goal
  proteinRemaining: number;  // negative when over goal
  isOverCalories: boolean;
  isProteinMet: boolean;
}

export interface CalendarCellData {
  dateKey: string; // YYYY-MM-DD
  dayNumber: number;
  inCurrentMonth: boolean;
  isToday: boolean;
  totals: DailyTotals;
  rings: RingMetrics;
}

export interface MonthSummary {
  daysLogged: number;
  avgCalories: number;
  avgProtein: number;
  calorieGoalHitDays: number;
  proteinGoalHitDays: number;
}

export function formatDateKey(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function parseDateKey(dateKey: string): Date {
  const [y, m, d] = dateKey.split('-').map(Number);
  return new Date(y, (m || 1) - 1, d || 1);
}

export function shiftDateKey(dateKey: string, deltaDays: number): string {
  const date = parseDateKey(dateKey);
  date.setDate(date.getDate() + deltaDays);
  return formatDateKey(date);
}

export function computeEntryNutrition(entry: FoodEntry): {
  calories: number;
  protein: number;
  carbs: number;
  fat: number;
} {
  return {
    calories: Math.round(entry.caloriesPerServing * entry.servings),
    protein: Math.round(entry.proteinPerServing * entry.servings * 10) / 10,
    carbs: Math.round(entry.carbsPerServing * entry.servings * 10) / 10,
    fat: Math.round(entry.fatPerServing * entry.servings * 10) / 10,
  };
}

export function aggregateEntries(entries: FoodEntry[]): DailyTotals {
  let calories = 0;
  let protein = 0;
  let carbs = 0;
  let fat = 0;

  for (const entry of entries) {
    const n = computeEntryNutrition(entry);
    calories += n.calories;
    protein += n.protein;
    carbs += n.carbs;
    fat += n.fat;
  }

  return {
    calories: Math.round(calories),
    protein: Math.round(protein * 10) / 10,
    carbs: Math.round(carbs * 10) / 10,
    fat: Math.round(fat * 10) / 10,
    entryCount: entries.length,
  };
}

export function getEntriesForDate(entries: FoodEntry[], dateKey: string): FoodEntry[] {
  return entries.filter((e) => e.date === dateKey);
}

export function computeRingMetrics(totals: DailyTotals, goals: UserGoals): RingMetrics {
  const safeCalGoal = Math.max(1, goals.calorieGoal);
  const safeProGoal = Math.max(1, goals.proteinGoal);

  const rawCalRatio = totals.calories / safeCalGoal;
  const rawProRatio = totals.protein / safeProGoal;

  return {
    calorieRatio: Math.max(0, Math.min(1, rawCalRatio)),
    proteinRatio: Math.max(0, Math.min(1, rawProRatio)),
    caloriePercent: Math.round(rawCalRatio * 100),
    proteinPercent: Math.round(rawProRatio * 100),
    caloriesRemaining: Math.round(safeCalGoal - totals.calories),
    proteinRemaining: Math.round((safeProGoal - totals.protein) * 10) / 10,
    isOverCalories: totals.calories > safeCalGoal,
    isProteinMet: totals.protein >= safeProGoal,
  };
}

/**
 * Calculates daily calorie & protein requirements using Mifflin-St Jeor BMR
 * and evidence-based protein targets by goal.
 */
export function calculateRecommendedGoals(profile: UserProfile): UserGoals {
  const bmr =
    profile.sex === 'male'
      ? 10 * profile.weightKg + 6.25 * profile.heightCm - 5 * profile.age + 5
      : 10 * profile.weightKg + 6.25 * profile.heightCm - 5 * profile.age - 161;

  const activityMultiplier: Record<ActivityLevel, number> = {
    sedentary: 1.2,
    light: 1.375,
    moderate: 1.55,
    active: 1.725,
  };

  const goalAdjustment: Record<FitnessGoal, number> = {
    lose: -400,
    maintain: 0,
    gain: 300,
  };

  const proteinPerKg: Record<FitnessGoal, number> = {
    lose: 1.8,
    maintain: 1.5,
    gain: 1.9,
  };

  const tdee = bmr * activityMultiplier[profile.activityLevel];
  const calorieGoal = Math.max(
    1200,
    Math.round((tdee + goalAdjustment[profile.fitnessGoal]) / 10) * 10
  );
  const proteinGoal = Math.max(45, Math.round(profile.weightKg * proteinPerKg[profile.fitnessGoal]));
  const fatGoal = Math.max(35, Math.round((calorieGoal * 0.27) / 9));
  const remainingCals = Math.max(0, calorieGoal - proteinGoal * 4 - fatGoal * 9);
  const carbsGoal = Math.max(50, Math.round(remainingCals / 4));

  return {
    calorieGoal,
    proteinGoal,
    carbsGoal,
    fatGoal,
  };
}

/**
 * Builds a complete Sunday-Saturday calendar grid (35 or 42 cells) for a given year & 0-indexed month.
 */
export function buildMonthCalendar(
  year: number,
  monthIndex: number,
  entries: FoodEntry[],
  goals: UserGoals,
  todayKey: string
): { cells: CalendarCellData[]; summary: MonthSummary } {
  const byDate = new Map<string, FoodEntry[]>();
  for (const entry of entries) {
    const list = byDate.get(entry.date);
    if (list) list.push(entry);
    else byDate.set(entry.date, [entry]);
  }

  const firstOfMonth = new Date(year, monthIndex, 1);
  const startDayOfWeek = firstOfMonth.getDay(); // 0 = Sunday
  const daysInMonth = new Date(year, monthIndex + 1, 0).getDate();
  const totalSlots = startDayOfWeek + daysInMonth <= 35 ? 35 : 42;

  const cells: CalendarCellData[] = [];
  let daysLogged = 0;
  let totalCaloriesMonth = 0;
  let totalProteinMonth = 0;
  let calorieGoalHitDays = 0;
  let proteinGoalHitDays = 0;

  for (let i = 0; i < totalSlots; i++) {
    const cellDate = new Date(year, monthIndex, 1 - startDayOfWeek + i);
    const dateKey = formatDateKey(cellDate);
    const inCurrentMonth = cellDate.getMonth() === monthIndex;
    const dayEntries = byDate.get(dateKey) ?? [];
    const totals = aggregateEntries(dayEntries);
    const rings = computeRingMetrics(totals, goals);

    if (inCurrentMonth && totals.entryCount > 0) {
      daysLogged += 1;
      totalCaloriesMonth += totals.calories;
      totalProteinMonth += totals.protein;
      if (totals.calories >= goals.calorieGoal * 0.8 && totals.calories <= goals.calorieGoal * 1.08) {
        calorieGoalHitDays += 1;
      }
      if (totals.protein >= goals.proteinGoal * 0.9) {
        proteinGoalHitDays += 1;
      }
    }

    cells.push({
      dateKey,
      dayNumber: cellDate.getDate(),
      inCurrentMonth,
      isToday: dateKey === todayKey,
      totals,
      rings,
    });
  }

  return {
    cells,
    summary: {
      daysLogged,
      avgCalories: daysLogged > 0 ? Math.round(totalCaloriesMonth / daysLogged) : 0,
      avgProtein: daysLogged > 0 ? Math.round((totalProteinMonth / daysLogged) * 10) / 10 : 0,
      calorieGoalHitDays,
      proteinGoalHitDays,
    },
  };
}

export function filterFoodCatalog(
  items: FoodItem[],
  category: FoodCategory | 'all',
  query: string
): FoodItem[] {
  const normalized = query.trim().toLowerCase();
  return items.filter((item) => {
    if (category !== 'all' && item.category !== category) {
      return false;
    }
    if (!normalized) return true;
    const haystack = [
      item.name,
      item.brand ?? '',
      item.servingLabel,
      ...(item.tags ?? []),
    ]
      .join(' ')
      .toLowerCase();
    return haystack.includes(normalized);
  });
}

export function groupEntriesByMeal(entries: FoodEntry[]): Record<MealType, FoodEntry[]> {
  const groups: Record<MealType, FoodEntry[]> = {
    breakfast: [],
    lunch: [],
    dinner: [],
    snack: [],
  };
  for (const entry of entries) {
    groups[entry.mealType].push(entry);
  }
  return groups;
}

export const MEAL_LABELS: Record<MealType, string> = {
  breakfast: 'Breakfast',
  lunch: 'Lunch',
  dinner: 'Dinner',
  snack: 'Snack',
};

export const CATEGORY_LABELS: Record<FoodCategory, string> = {
  'south-indian': 'South Indian',
  'fast-food': 'Fast Food',
  drinks: 'Drinks & Sodas',
  staples: 'Everyday Staples',
  custom: 'Custom',
};

export function formatReadableDate(dateKey: string, todayKey: string): string {
  if (dateKey === todayKey) return 'Today';
  const yesterday = shiftDateKey(todayKey, -1);
  if (dateKey === yesterday) return 'Yesterday';
  const d = parseDateKey(dateKey);
  return d.toLocaleDateString('en-US', {
    weekday: 'short',
    month: 'short',
    day: 'numeric',
  });
}

export function formatMonthTitle(year: number, monthIndex: number): string {
  return new Date(year, monthIndex, 1).toLocaleDateString('en-US', {
    month: 'long',
    year: 'numeric',
  });
}
