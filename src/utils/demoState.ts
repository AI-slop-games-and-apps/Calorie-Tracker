import type { AppState, FoodEntry, FoodItem } from '../types/nutrition';
import { buildSeedEntries } from '../data/seedData';

/**
 * Shows the "Disable Demo" shortcut in the main header only on first-time demo
 * sessions before the user disables demo mode or logs their first real meal.
 * Once disabled or after the first meal is logged, demo controls live exclusively
 * inside the Settings dialog.
 */
export function shouldShowHeaderDemoButton(
  state: Pick<AppState, 'demoMode' | 'hasLoggedFirstMeal'>
): boolean {
  return state.demoMode && !state.hasLoggedFirstMeal;
}

/**
 * Removes all mock/demo data and disables demo mode.
 */
export function disableDemoMode(state: AppState): AppState {
  return {
    ...state,
    demoMode: false,
    entries: [],
  };
}

/**
 * Enables demo mode from Settings by loading sample month entries.
 * Does not re-expose the header shortcut if the user has already logged a meal.
 */
export function enableDemoMode(
  state: AppState,
  referenceDate: Date = new Date()
): AppState {
  return {
    ...state,
    demoMode: true,
    entries: buildSeedEntries(referenceDate),
  };
}

/**
 * Adds a user-logged meal entry.
 * If demo mode is currently active, all mock demo entries are cleared first so
 * the user's log starts clean with their newly added meal, demo mode turns off,
 * and `hasLoggedFirstMeal` becomes true so demo controls move to Settings only.
 */
export function addUserMealEntry(
  state: AppState,
  newEntry: FoodEntry,
  savedCustomFood?: FoodItem
): AppState {
  const nextEntries = state.demoMode ? [newEntry] : [newEntry, ...state.entries];
  const nextCustomFoods = savedCustomFood
    ? [savedCustomFood, ...state.customFoods]
    : state.customFoods;

  return {
    ...state,
    demoMode: false,
    hasLoggedFirstMeal: true,
    entries: nextEntries,
    customFoods: nextCustomFoods,
  };
}
