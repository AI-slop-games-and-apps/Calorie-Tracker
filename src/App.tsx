import { useEffect, useMemo, useState } from 'react';
import {
  CalendarDays,
  ChevronLeft,
  ChevronRight,
  FlaskConicalOff,
  Home,
  Moon,
  PlusCircle,
  PieChart,
  Settings,
  Sun,
} from 'lucide-react';
import type {
  AccentId,
  AppState,
  FoodEntry,
  FoodItem,
  MealType,
  ThemeMode,
  UserGoals,
  UserProfile,
} from './types/nutrition';
import { FOOD_CATALOG } from './data/foodCatalog';
import { loadAppState, saveAppState } from './services/storageService';
import {
  addUserMealEntry,
  disableDemoMode,
  enableDemoMode,
  shouldShowHeaderDemoButton,
} from './utils/demoState';
import { useTheme } from './hooks/useTheme';
import {
  aggregateEntries,
  computeRingMetrics,
  formatDateKey,
  formatReadableDate,
  getEntriesForDate,
  parseDateKey,
  shiftDateKey,
} from './utils/nutrition';
import { OverviewPanel } from './components/OverviewPanel';
import { AddCaloriePanel } from './components/AddCaloriePanel';
import { DailyLogList } from './components/DailyLogList';
import { HistoryCalendar } from './components/HistoryCalendar';
import { SettingsDialog, type SettingsTab } from './components/SettingsDialog';

type PrimaryView = 'home' | 'history';
type HomeSubTab = 'overview' | 'add';

export default function App() {
  const todayKey = useMemo(() => formatDateKey(new Date()), []);
  const [state, setState] = useState<AppState>(() => loadAppState());
  const [primaryView, setPrimaryView] = useState<PrimaryView>('home');
  const [homeTab, setHomeTab] = useState<HomeSubTab>('overview');
  const [selectedDateKey, setSelectedDateKey] = useState<string>(todayKey);
  const [settingsOpen, setSettingsOpen] = useState(false);
  const [settingsTab, setSettingsTab] = useState<SettingsTab>('appearance');

  const { effectiveDarkMode } = useTheme(state.themeMode, state.accentId);

  useEffect(() => {
    saveAppState(state);
  }, [state]);

  const combinedCatalog = useMemo(
    () => [...state.customFoods, ...FOOD_CATALOG],
    [state.customFoods]
  );

  const selectedDayEntries = useMemo(
    () => getEntriesForDate(state.entries, selectedDateKey),
    [state.entries, selectedDateKey]
  );

  const selectedDayTotals = useMemo(
    () => aggregateEntries(selectedDayEntries),
    [selectedDayEntries]
  );

  const selectedDayRings = useMemo(
    () => computeRingMetrics(selectedDayTotals, state.goals),
    [selectedDayTotals, state.goals]
  );

  // Per THEMING.md Section 4: top-bar toggle switches light/dark only, leaving accentId untouched
  const handleToggleDarkMode = () => {
    setState((prev) => ({
      ...prev,
      themeMode: effectiveDarkMode ? 'light' : 'dark',
    }));
  };

  const handleChangeThemeMode = (themeMode: ThemeMode) => {
    setState((prev) => ({ ...prev, themeMode }));
  };

  const handleChangeAccentId = (accentId: AccentId) => {
    setState((prev) => ({ ...prev, accentId }));
  };

  const handleSaveGoalsAndProfile = (goals: UserGoals, profile: UserProfile) => {
    setState((prev) => ({ ...prev, goals, profile }));
  };

  const handleAddCatalogFood = (item: FoodItem, mealType: MealType, servings: number) => {
    const newEntry: FoodEntry = {
      id: `entry-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
      date: selectedDateKey,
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
      createdAt: new Date().toISOString(),
    };
    setState((prev) => addUserMealEntry(prev, newEntry));
  };

  const handleAddCustomFood = (input: {
    name: string;
    servingLabel: string;
    calories: number;
    protein: number;
    carbs: number;
    fat: number;
    mealType: MealType;
    servings: number;
    saveToCatalog: boolean;
  }) => {
    const foodId = `custom-${Date.now()}`;
    const newEntry: FoodEntry = {
      id: `entry-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
      date: selectedDateKey,
      foodId,
      name: input.name,
      category: 'custom',
      mealType: input.mealType,
      servingLabel: input.servingLabel,
      servings: input.servings,
      caloriesPerServing: input.calories,
      proteinPerServing: input.protein,
      carbsPerServing: input.carbs,
      fatPerServing: input.fat,
      createdAt: new Date().toISOString(),
    };

    const savedCustomFood: FoodItem | undefined = input.saveToCatalog
      ? {
          id: foodId,
          name: input.name,
          category: 'staples',
          servingLabel: input.servingLabel,
          calories: input.calories,
          protein: input.protein,
          carbs: input.carbs,
          fat: input.fat,
          tags: ['custom'],
        }
      : undefined;

    setState((prev) => addUserMealEntry(prev, newEntry, savedCustomFood));
  };

  const handleUpdateServings = (entryId: string, nextServings: number) => {
    setState((prev) => ({
      ...prev,
      entries: prev.entries.map((entry) =>
        entry.id === entryId ? { ...entry, servings: nextServings } : entry
      ),
    }));
  };

  const handleDeleteEntry = (entryId: string) => {
    setState((prev) => ({
      ...prev,
      entries: prev.entries.filter((entry) => entry.id !== entryId),
    }));
  };

  const handleDisableDemo = () => {
    setState((prev) => disableDemoMode(prev));
  };

  const handleEnableDemo = () => {
    setState((prev) => enableDemoMode(prev, new Date()));
    setSelectedDateKey(todayKey);
  };

  const showHeaderDemoButton = shouldShowHeaderDemoButton(state);

  const openSettings = (tab: SettingsTab) => {
    setSettingsTab(tab);
    setSettingsOpen(true);
  };

  const dateLabel = formatReadableDate(selectedDateKey, todayKey);
  const selectedDayNumber = parseDateKey(selectedDateKey).getDate();
  const isTodaySelected = selectedDateKey === todayKey;

  return (
    <div className="min-h-screen flex flex-col bg-[var(--fl-canvas)] text-[var(--fl-text-primary)]">
      {/* Top App Bar — 3-Zone Contract on Desktop, Compact Mobile Bar with Inline Date Stepper */}
      <header className="sticky top-0 z-30 border-b border-[var(--fl-border)] bg-[var(--fl-surface)]/92 backdrop-blur-md">
        <div className="max-w-6xl mx-auto px-3 sm:px-6 h-14 sm:h-16 flex items-center justify-between gap-2 sm:gap-8">
          {/* Zone 1: Brand Wordmark */}
          <button
            type="button"
            onClick={() => setPrimaryView('home')}
            className="inline-flex items-center gap-2 sm:gap-2.5 text-[15px] sm:text-lg font-bold tracking-tight text-[var(--fl-text-primary)] whitespace-nowrap shrink-0 min-w-0"
          >
            <svg
              width="24"
              height="24"
              viewBox="0 0 64 64"
              fill="none"
              aria-hidden="true"
              className="shrink-0"
            >
              <rect width="64" height="64" rx="16" fill="var(--fl-accent)" />
              <circle cx="32" cy="32" r="20" stroke="rgba(255,255,255,0.28)" strokeWidth="5.5" />
              <circle
                cx="32"
                cy="32"
                r="20"
                stroke="var(--fl-on-accent)"
                strokeWidth="5.5"
                strokeLinecap="round"
                strokeDasharray="94 126"
                transform="rotate(-90 32 32)"
              />
              <circle cx="32" cy="32" r="11" stroke="rgba(255,255,255,0.3)" strokeWidth="4.5" />
              <circle
                cx="32"
                cy="32"
                r="11"
                stroke="var(--fl-on-accent)"
                strokeWidth="4.5"
                strokeLinecap="round"
                strokeDasharray="54 70"
                transform="rotate(-90 32 32)"
              />
            </svg>
            <span className={showHeaderDemoButton ? 'hidden min-[410px]:inline' : 'inline'}>
              CalorieLink
            </span>
          </button>

          {/* Compact Mobile Date Stepper in Top Bar (small screens on Home) */}
          {primaryView === 'home' && (
            <div
              className="flex sm:hidden items-center rounded-xl border border-[var(--fl-border)] bg-[var(--fl-surface-subtle)] p-0.5 shrink-0"
              aria-label={`Selected date ${dateLabel} (${selectedDateKey})`}
            >
              <button
                type="button"
                onClick={() => setSelectedDateKey((d) => shiftDateKey(d, -1))}
                aria-label="Previous day"
                className="w-8 h-8 inline-flex items-center justify-center rounded-lg text-[var(--fl-text-primary)] hover:bg-[var(--fl-surface-muted)] transition-colors"
              >
                <ChevronLeft className="w-4 h-4" aria-hidden="true" />
              </button>
              <button
                type="button"
                onClick={() => {
                  if (!isTodaySelected) setSelectedDateKey(todayKey);
                }}
                title={isTodaySelected ? `${dateLabel} (${selectedDateKey})` : `${dateLabel} — Tap to return to Today`}
                aria-label={isTodaySelected ? `Day ${selectedDayNumber}, Today` : `Day ${selectedDayNumber}, tap to jump to Today`}
                className={`min-w-[30px] h-8 px-1.5 rounded-lg font-num text-sm font-bold inline-flex items-center justify-center transition-colors ${
                  isTodaySelected
                    ? 'text-[var(--fl-accent)]'
                    : 'text-[var(--fl-text-primary)] bg-[var(--fl-accent-tonal)]'
                }`}
              >
                {selectedDayNumber}
              </button>
              <button
                type="button"
                onClick={() => setSelectedDateKey((d) => shiftDateKey(d, 1))}
                aria-label="Next day"
                className="w-8 h-8 inline-flex items-center justify-center rounded-lg text-[var(--fl-text-primary)] hover:bg-[var(--fl-surface-muted)] transition-colors"
              >
                <ChevronRight className="w-4 h-4" aria-hidden="true" />
              </button>
            </div>
          )}

          {/* Zone 2: Desktop Primary Navigation (Home & History only per Navigation Hygiene) */}
          <nav
            aria-label="Primary navigation"
            className="hidden md:flex items-center gap-6"
          >
            <button
              type="button"
              onClick={() => setPrimaryView('home')}
              aria-current={primaryView === 'home' ? 'page' : undefined}
              className={`py-2 text-sm font-semibold border-b-2 transition-colors whitespace-nowrap shrink-0 ${
                primaryView === 'home'
                  ? 'border-[var(--fl-accent)] text-[var(--fl-accent)]'
                  : 'border-transparent text-[var(--fl-text-secondary)] hover:text-[var(--fl-text-primary)]'
              }`}
            >
              Home
            </button>
            <button
              type="button"
              onClick={() => setPrimaryView('history')}
              aria-current={primaryView === 'history' ? 'page' : undefined}
              className={`py-2 text-sm font-semibold border-b-2 transition-colors whitespace-nowrap shrink-0 ${
                primaryView === 'history'
                  ? 'border-[var(--fl-accent)] text-[var(--fl-accent)]'
                  : 'border-transparent text-[var(--fl-text-secondary)] hover:text-[var(--fl-text-primary)]'
              }`}
            >
              History
            </button>
          </nav>

          {/* Zone 3: First-Time Disable Demo + Theme Toggle + Settings */}
          <div className="flex items-center gap-1.5 sm:gap-2 shrink-0">
            {showHeaderDemoButton && (
              <button
                type="button"
                onClick={handleDisableDemo}
                aria-label="Disable demo mode and remove sample data"
                title="Remove sample demo data"
                className="inline-flex items-center gap-1.5 px-2 sm:px-3 py-2 rounded-xl border border-[var(--fl-accent-border)] bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)] hover:bg-[var(--fl-accent)] hover:text-[var(--fl-on-accent)] text-xs font-semibold transition-colors whitespace-nowrap shrink-0 min-h-[36px] sm:min-h-[40px]"
              >
                <FlaskConicalOff className="w-3.5 h-3.5 shrink-0" aria-hidden="true" />
                <span className="hidden min-[360px]:inline sm:hidden">No Demo</span>
                <span className="hidden sm:inline">Disable Demo</span>
              </button>
            )}

            <button
              type="button"
              onClick={handleToggleDarkMode}
              aria-label={effectiveDarkMode ? 'Switch to light mode' : 'Switch to dark mode'}
              title={effectiveDarkMode ? 'Switch to light mode' : 'Switch to dark mode'}
              className="w-9 h-9 sm:w-10 sm:h-10 inline-flex items-center justify-center rounded-xl border border-[var(--fl-border)] bg-[var(--fl-surface-subtle)] text-[var(--fl-text-primary)] hover:bg-[var(--fl-surface-muted)] transition-colors"
            >
              {effectiveDarkMode ? (
                <Sun className="w-4 h-4" aria-hidden="true" />
              ) : (
                <Moon className="w-4 h-4" aria-hidden="true" />
              )}
            </button>

            <button
              type="button"
              onClick={() => openSettings('appearance')}
              aria-label="Open settings"
              className="hidden sm:inline-flex items-center gap-2 px-3.5 py-2 rounded-xl border border-[var(--fl-border)] bg-[var(--fl-surface-subtle)] text-xs font-semibold text-[var(--fl-text-primary)] hover:bg-[var(--fl-surface-muted)] transition-colors whitespace-nowrap shrink-0 min-h-[40px]"
            >
              <Settings className="w-4 h-4" aria-hidden="true" />
              Settings
            </button>
          </div>
        </div>
      </header>

      {/* Main Content Container */}
      <main className="flex-1 max-w-6xl w-full mx-auto px-4 sm:px-6 py-3.5 sm:py-7 pb-24 md:pb-10">
        {primaryView === 'home' ? (
          <div className="space-y-4 sm:space-y-6">
            {/* Home Header Row: Desktop Date Selector + Sub-Tab Switcher (Overview | Add Calorie) */}
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 sm:gap-4">
              {/* Full Date Stepper (sm+ screens; small screens use compact top-bar stepper) */}
              <div className="hidden sm:flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => setSelectedDateKey((d) => shiftDateKey(d, -1))}
                  aria-label="Previous day"
                  className="w-10 h-10 inline-flex items-center justify-center rounded-xl border border-[var(--fl-border)] bg-[var(--fl-surface)] hover:bg-[var(--fl-surface-muted)] text-[var(--fl-text-primary)] transition-colors"
                >
                  <ChevronLeft className="w-4 h-4" aria-hidden="true" />
                </button>
                <div className="min-w-[144px] text-center">
                  <h1 className="text-base sm:text-lg font-bold text-[var(--fl-text-primary)] leading-tight">
                    {dateLabel}
                  </h1>
                  <div className="font-num text-xs text-[var(--fl-text-muted)]">
                    {selectedDateKey}
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => setSelectedDateKey((d) => shiftDateKey(d, 1))}
                  aria-label="Next day"
                  className="w-10 h-10 inline-flex items-center justify-center rounded-xl border border-[var(--fl-border)] bg-[var(--fl-surface)] hover:bg-[var(--fl-surface-muted)] text-[var(--fl-text-primary)] transition-colors"
                >
                  <ChevronRight className="w-4 h-4" aria-hidden="true" />
                </button>

                {selectedDateKey !== todayKey && (
                  <button
                    type="button"
                    onClick={() => setSelectedDateKey(todayKey)}
                    className="ml-1 px-3 py-2 text-xs font-semibold rounded-lg bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)] border border-[var(--fl-accent-border)] min-h-[38px] whitespace-nowrap"
                  >
                    Back to Today
                  </button>
                )}
              </div>

              {/* Home Tabs: Overview | Add Calorie */}
              <div
                className="grid grid-cols-2 sm:inline-flex p-1 rounded-xl bg-[var(--fl-surface)] border border-[var(--fl-border)]"
                role="tablist"
                aria-label="Home workspace tabs"
              >
                <button
                  type="button"
                  role="tab"
                  aria-selected={homeTab === 'overview'}
                  onClick={() => setHomeTab('overview')}
                  className={`inline-flex items-center justify-center gap-2 px-4 py-2 rounded-lg text-xs sm:text-sm font-semibold transition-colors whitespace-nowrap min-h-[40px] ${
                    homeTab === 'overview'
                      ? 'bg-[var(--fl-accent)] text-[var(--fl-on-accent)]'
                      : 'text-[var(--fl-text-secondary)] hover:text-[var(--fl-text-primary)]'
                  }`}
                >
                  <PieChart className="w-4 h-4" aria-hidden="true" />
                  Overview
                </button>
                <button
                  type="button"
                  role="tab"
                  aria-selected={homeTab === 'add'}
                  onClick={() => setHomeTab('add')}
                  className={`inline-flex items-center justify-center gap-2 px-4 py-2 rounded-lg text-xs sm:text-sm font-semibold transition-colors whitespace-nowrap min-h-[40px] ${
                    homeTab === 'add'
                      ? 'bg-[var(--fl-accent)] text-[var(--fl-on-accent)]'
                      : 'text-[var(--fl-text-secondary)] hover:text-[var(--fl-text-primary)]'
                  }`}
                >
                  <PlusCircle className="w-4 h-4" aria-hidden="true" />
                  Add Calorie
                </button>
              </div>
            </div>

            {/* Primary Home Workspace Surface (Overview OR Add Calorie) */}
            <div className="rounded-2xl bg-[var(--fl-surface)] border border-[var(--fl-border)] p-5 sm:p-6">
              {homeTab === 'overview' ? (
                <OverviewPanel
                  totals={selectedDayTotals}
                  goals={state.goals}
                  rings={selectedDayRings}
                  dayEntries={selectedDayEntries}
                  onOpenGoals={() => openSettings('goals')}
                  onSwitchToAdd={() => setHomeTab('add')}
                />
              ) : (
                <AddCaloriePanel
                  catalog={combinedCatalog}
                  onAddCatalogFood={handleAddCatalogFood}
                  onAddCustomFood={handleAddCustomFood}
                />
              )}
            </div>

            {/* Persistent Daily Eaten List Directly Below Overview / Add Calorie */}
            <DailyLogList
              dateLabel={dateLabel}
              entries={selectedDayEntries}
              totalCalories={selectedDayTotals.calories}
              totalProtein={selectedDayTotals.protein}
              onUpdateServings={handleUpdateServings}
              onDeleteEntry={handleDeleteEntry}
              onEmptyAction={() => setHomeTab('add')}
              emptyActionLabel="Add first meal"
            />
          </div>
        ) : (
          <div className="space-y-5">
            <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-2">
              <div>
                <h1 className="text-xl sm:text-2xl font-bold text-[var(--fl-text-primary)]">
                  Monthly History
                </h1>
                <p className="text-xs sm:text-sm text-[var(--fl-text-secondary)] mt-0.5">
                  Daily calories and protein inside each ring, scaled to your{' '}
                  <span className="font-num font-semibold text-[var(--fl-text-primary)]">
                    {state.goals.calorieGoal.toLocaleString()} kcal
                  </span>{' '}
                  and{' '}
                  <span className="font-num font-semibold text-[var(--fl-protein)]">
                    {state.goals.proteinGoal}g
                  </span>{' '}
                  daily requirements.
                </p>
              </div>
            </div>

            <HistoryCalendar
              entries={state.entries}
              goals={state.goals}
              todayKey={todayKey}
              selectedDateKey={selectedDateKey}
              onSelectDate={setSelectedDateKey}
              onOpenDateInHome={(dateKey) => {
                setSelectedDateKey(dateKey);
                setPrimaryView('home');
                setHomeTab('overview');
              }}
            />
          </div>
        )}
      </main>

      {/* Mobile Material 3 Bottom Navigation Bar (hidden on md+ desktop, <= 60px tall) */}
      <nav
        aria-label="Mobile navigation"
        className="md:hidden fixed bottom-0 left-0 right-0 z-40 border-t border-[var(--fl-border)] bg-[var(--fl-surface)]/95 backdrop-blur-md"
      >
        <div className="grid grid-cols-3 h-[60px] max-w-md mx-auto">
          <button
            type="button"
            onClick={() => setPrimaryView('home')}
            aria-current={primaryView === 'home' ? 'page' : undefined}
            className="flex flex-col items-center justify-center gap-0.5"
          >
            <span
              className={`px-4 py-1 rounded-full transition-colors ${
                primaryView === 'home'
                  ? 'bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)]'
                  : 'text-[var(--fl-text-muted)]'
              }`}
            >
              <Home className="w-5 h-5" aria-hidden="true" />
            </span>
            <span
              className={`text-[11px] font-semibold ${
                primaryView === 'home'
                  ? 'text-[var(--fl-accent)]'
                  : 'text-[var(--fl-text-muted)]'
              }`}
            >
              Home
            </span>
          </button>

          <button
            type="button"
            onClick={() => setPrimaryView('history')}
            aria-current={primaryView === 'history' ? 'page' : undefined}
            className="flex flex-col items-center justify-center gap-0.5"
          >
            <span
              className={`px-4 py-1 rounded-full transition-colors ${
                primaryView === 'history'
                  ? 'bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)]'
                  : 'text-[var(--fl-text-muted)]'
              }`}
            >
              <CalendarDays className="w-5 h-5" aria-hidden="true" />
            </span>
            <span
              className={`text-[11px] font-semibold ${
                primaryView === 'history'
                  ? 'text-[var(--fl-accent)]'
                  : 'text-[var(--fl-text-muted)]'
              }`}
            >
              History
            </span>
          </button>

          <button
            type="button"
            onClick={() => openSettings('appearance')}
            className="flex flex-col items-center justify-center gap-0.5"
          >
            <span
              className={`px-4 py-1 rounded-full transition-colors ${
                settingsOpen
                  ? 'bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)]'
                  : 'text-[var(--fl-text-muted)]'
              }`}
            >
              <Settings className="w-5 h-5" aria-hidden="true" />
            </span>
            <span
              className={`text-[11px] font-semibold ${
                settingsOpen
                  ? 'text-[var(--fl-accent)]'
                  : 'text-[var(--fl-text-muted)]'
              }`}
            >
              Settings
            </span>
          </button>
        </div>
      </nav>

      {/* Settings Dialog (Appearance, Daily Goals, Demo Data, About) */}
      <SettingsDialog
        open={settingsOpen}
        initialTab={settingsTab}
        themeMode={state.themeMode}
        accentId={state.accentId}
        effectiveDarkMode={effectiveDarkMode}
        goals={state.goals}
        profile={state.profile}
        demoMode={state.demoMode}
        onClose={() => setSettingsOpen(false)}
        onChangeThemeMode={handleChangeThemeMode}
        onChangeAccentId={handleChangeAccentId}
        onSaveGoalsAndProfile={handleSaveGoalsAndProfile}
        onDisableDemo={handleDisableDemo}
        onEnableDemo={handleEnableDemo}
      />
    </div>
  );
}
