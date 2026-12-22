import test from 'node:test';
import assert from 'node:assert/strict';
import type { FoodEntry, UserGoals } from '../types/nutrition';
import { FOOD_CATALOG } from '../data/foodCatalog';
import {
  aggregateEntries,
  buildMonthCalendar,
  calculateRecommendedGoals,
  computeRingMetrics,
  filterFoodCatalog,
} from './nutrition';

const SAMPLE_GOALS: UserGoals = {
  calorieGoal: 2000,
  proteinGoal: 100,
  carbsGoal: 250,
  fatGoal: 65,
};

const SAMPLE_ENTRIES: FoodEntry[] = [
  {
    id: 'e1',
    date: '2026-12-10',
    foodId: 'si-masala-dosa',
    name: 'Masala Dosa',
    category: 'south-indian',
    mealType: 'breakfast',
    servingLabel: '1 dosa',
    servings: 1,
    caloriesPerServing: 385,
    proteinPerServing: 8.6,
    carbsPerServing: 56,
    fatPerServing: 14,
    createdAt: '2026-12-10T08:00:00Z',
  },
  {
    id: 'e2',
    date: '2026-12-10',
    foodId: 'ff-kfc-zinger',
    name: 'KFC Zinger Burger',
    brand: 'KFC',
    category: 'fast-food',
    mealType: 'lunch',
    servingLabel: '1 burger',
    servings: 1.5,
    caloriesPerServing: 490,
    proteinPerServing: 24,
    carbsPerServing: 45,
    fatPerServing: 23,
    createdAt: '2026-12-10T13:00:00Z',
  },
];

test('aggregateEntries multiplies servings and sums macros accurately', () => {
  const totals = aggregateEntries(SAMPLE_ENTRIES);
  assert.equal(totals.calories, 385 + 735); // 1120
  assert.equal(totals.protein, 44.6); // 8.6 + 36
  assert.equal(totals.entryCount, 2);
});

test('computeRingMetrics clamps SVG ratio at 1.0 while preserving true percentage', () => {
  const over = computeRingMetrics(
    { calories: 2500, protein: 125, carbs: 300, fat: 80, entryCount: 4 },
    SAMPLE_GOALS
  );
  assert.equal(over.calorieRatio, 1);
  assert.equal(over.proteinRatio, 1);
  assert.equal(over.caloriePercent, 125);
  assert.equal(over.proteinPercent, 125);
  assert.equal(over.isOverCalories, true);
  assert.equal(over.isProteinMet, true);
  assert.equal(over.caloriesRemaining, -500);
});

test('buildMonthCalendar builds complete week-aligned month grid with summary metrics', () => {
  const { cells, summary } = buildMonthCalendar(
    2026,
    11, // December
    SAMPLE_ENTRIES,
    SAMPLE_GOALS,
    '2026-12-22'
  );
  assert.ok(cells.length === 35 || cells.length === 42);
  const dec10 = cells.find((c) => c.dateKey === '2026-12-10');
  assert.ok(dec10);
  assert.equal(dec10.dayNumber, 10);
  assert.equal(dec10.totals.calories, 1120);
  assert.equal(dec10.totals.protein, 44.6);
  assert.equal(summary.daysLogged, 1);
  assert.equal(summary.avgCalories, 1120);
});

test('filterFoodCatalog finds South Indian, KFC, Coca-Cola, and Pepsi items', () => {
  assert.ok(filterFoodCatalog(FOOD_CATALOG, 'south-indian', 'dosa').length >= 3);
  assert.ok(filterFoodCatalog(FOOD_CATALOG, 'fast-food', 'kfc').length >= 5);
  assert.ok(filterFoodCatalog(FOOD_CATALOG, 'drinks', 'coca-cola').length >= 2);
  assert.ok(filterFoodCatalog(FOOD_CATALOG, 'drinks', 'pepsi').length >= 2);
});

test('calculateRecommendedGoals scales daily targets by fitness goal', () => {
  const lose = calculateRecommendedGoals({
    age: 28,
    sex: 'male',
    heightCm: 175,
    weightKg: 75,
    activityLevel: 'moderate',
    fitnessGoal: 'lose',
  });
  const gain = calculateRecommendedGoals({
    age: 28,
    sex: 'male',
    heightCm: 175,
    weightKg: 75,
    activityLevel: 'moderate',
    fitnessGoal: 'gain',
  });
  assert.ok(gain.calorieGoal > lose.calorieGoal);
  assert.ok(lose.proteinGoal >= 100);
});
