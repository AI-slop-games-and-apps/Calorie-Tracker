import test from 'node:test';
import assert from 'node:assert/strict';
import type { AppState, FoodEntry } from '../types/nutrition';
import { buildSeedEntries, DEFAULT_GOALS, DEFAULT_PROFILE } from '../data/seedData';
import {
  addUserMealEntry,
  disableDemoMode,
  enableDemoMode,
  shouldShowHeaderDemoButton,
} from './demoState';

function makeInitialDemoState(): AppState {
  return {
    themeMode: 'system',
    accentId: 'cobalt',
    goals: { ...DEFAULT_GOALS },
    profile: { ...DEFAULT_PROFILE },
    entries: buildSeedEntries(new Date(2026, 11, 22)),
    customFoods: [],
    seeded: true,
    demoMode: true,
    hasLoggedFirstMeal: false,
  };
}

const SAMPLE_USER_ENTRY: FoodEntry = {
  id: 'entry-user-1',
  date: '2026-12-22',
  foodId: 'si-idli',
  name: 'Steamed Idli (2 pcs)',
  category: 'south-indian',
  mealType: 'breakfast',
  servingLabel: '2 pieces (120g)',
  servings: 1,
  caloriesPerServing: 146,
  proteinPerServing: 4.8,
  carbsPerServing: 29,
  fatPerServing: 0.6,
  createdAt: '2026-12-22T08:00:00.000Z',
};

test('first-time state shows header Disable Demo button with seeded data', () => {
  const state = makeInitialDemoState();
  assert.equal(shouldShowHeaderDemoButton(state), true);
  assert.ok(state.entries.length > 0);
});

test('disableDemoMode removes all mock entries and hides header button', () => {
  const initial = makeInitialDemoState();
  const next = disableDemoMode(initial);
  assert.equal(next.demoMode, false);
  assert.equal(next.entries.length, 0);
  assert.equal(shouldShowHeaderDemoButton(next), false);
});

test('adding first meal while in demo mode removes all mock data and disables header button', () => {
  const initial = makeInitialDemoState();
  const afterFirstMeal = addUserMealEntry(initial, SAMPLE_USER_ENTRY);

  assert.equal(afterFirstMeal.demoMode, false);
  assert.equal(afterFirstMeal.hasLoggedFirstMeal, true);
  assert.equal(afterFirstMeal.entries.length, 1);
  assert.equal(afterFirstMeal.entries[0].id, 'entry-user-1');
  assert.equal(shouldShowHeaderDemoButton(afterFirstMeal), false);
});

test('adding a second meal appends normally without deleting the first meal', () => {
  const afterFirst = addUserMealEntry(makeInitialDemoState(), SAMPLE_USER_ENTRY);
  const secondEntry: FoodEntry = {
    ...SAMPLE_USER_ENTRY,
    id: 'entry-user-2',
    foodId: 'ff-kfc-zinger',
    name: 'KFC Zinger Burger',
    caloriesPerServing: 490,
  };
  const afterSecond = addUserMealEntry(afterFirst, secondEntry);

  assert.equal(afterSecond.entries.length, 2);
  assert.equal(afterSecond.entries[0].id, 'entry-user-2');
  assert.equal(afterSecond.entries[1].id, 'entry-user-1');
  assert.equal(afterSecond.demoMode, false);
});

test('re-enabling demo from Settings after first meal keeps header button hidden', () => {
  const afterFirst = addUserMealEntry(makeInitialDemoState(), SAMPLE_USER_ENTRY);
  const reEnabled = enableDemoMode(afterFirst, new Date(2026, 11, 22));

  assert.equal(reEnabled.demoMode, true);
  assert.equal(reEnabled.hasLoggedFirstMeal, true);
  assert.ok(reEnabled.entries.length > 1);
  // Setting stays exclusively in Settings once the user has logged their first meal
  assert.equal(shouldShowHeaderDemoButton(reEnabled), false);
});
