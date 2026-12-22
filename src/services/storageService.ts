import type { AppState } from '../types/nutrition';
import { buildSeedEntries, DEFAULT_GOALS, DEFAULT_PROFILE } from '../data/seedData';
import { migrateLegacyThemeFields } from '../utils/theming';

const STORAGE_KEY = 'calorielink.state.v1';

export function createInitialState(referenceDate: Date = new Date()): AppState {
  return {
    themeMode: 'system',
    accentId: 'cobalt',
    goals: { ...DEFAULT_GOALS },
    profile: { ...DEFAULT_PROFILE },
    entries: buildSeedEntries(referenceDate),
    customFoods: [],
    seeded: true,
    demoMode: true,
    hasLoggedFirstMeal: false,
  };
}

export function loadAppState(): AppState {
  try {
    const rawText = window.localStorage.getItem(STORAGE_KEY);
    if (!rawText) {
      return createInitialState();
    }
    const parsed = JSON.parse(rawText) as Record<string, unknown>;
    const { themeMode, accentId } = migrateLegacyThemeFields(parsed);

    const goals =
      parsed.goals && typeof parsed.goals === 'object'
        ? { ...DEFAULT_GOALS, ...(parsed.goals as Partial<AppState['goals']>) }
        : { ...DEFAULT_GOALS };

    const profile =
      parsed.profile && typeof parsed.profile === 'object'
        ? { ...DEFAULT_PROFILE, ...(parsed.profile as Partial<AppState['profile']>) }
        : { ...DEFAULT_PROFILE };

    const entries = Array.isArray(parsed.entries)
      ? (parsed.entries as AppState['entries'])
      : buildSeedEntries();

    const customFoods = Array.isArray(parsed.customFoods)
      ? (parsed.customFoods as AppState['customFoods'])
      : [];

    const allSeededEntries =
      entries.length > 0 && entries.every((entry) => entry.id.startsWith('seed-'));
    const hasNonSeedEntry = entries.some((entry) => !entry.id.startsWith('seed-'));

    const demoMode =
      typeof parsed.demoMode === 'boolean' ? parsed.demoMode : allSeededEntries;
    const hasLoggedFirstMeal =
      typeof parsed.hasLoggedFirstMeal === 'boolean'
        ? parsed.hasLoggedFirstMeal
        : hasNonSeedEntry;

    return {
      themeMode,
      accentId,
      goals,
      profile,
      entries,
      customFoods,
      seeded: parsed.seeded !== false,
      demoMode,
      hasLoggedFirstMeal,
    };
  } catch {
    return createInitialState();
  }
}

export function saveAppState(state: AppState): void {
  try {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Ignore storage quota errors gracefully
  }
}
