import React, { useMemo, useState } from 'react';
import { Check, Plus, Search } from 'lucide-react';
import type { FoodCategory, FoodItem, MealType } from '../types/nutrition';
import { CATEGORY_LABELS, filterFoodCatalog, MEAL_LABELS } from '../utils/nutrition';

interface AddCaloriePanelProps {
  catalog: FoodItem[];
  onAddCatalogFood: (item: FoodItem, mealType: MealType, servings: number) => void;
  onAddCustomFood: (input: {
    name: string;
    servingLabel: string;
    calories: number;
    protein: number;
    carbs: number;
    fat: number;
    mealType: MealType;
    servings: number;
    saveToCatalog: boolean;
  }) => void;
}

const CATEGORY_TABS: Array<{ id: FoodCategory | 'all'; label: string }> = [
  { id: 'all', label: 'All' },
  { id: 'south-indian', label: 'South Indian' },
  { id: 'fast-food', label: 'Fast Food (KFC & more)' },
  { id: 'drinks', label: 'Drinks (Coke, Pepsi)' },
  { id: 'staples', label: 'Staples' },
  { id: 'custom', label: 'Custom Entry' },
];

const MEAL_OPTIONS: MealType[] = ['breakfast', 'lunch', 'dinner', 'snack'];
const SERVING_PRESETS = [0.5, 1, 1.5, 2];

export const AddCaloriePanel: React.FC<AddCaloriePanelProps> = ({
  catalog,
  onAddCatalogFood,
  onAddCustomFood,
}) => {
  const [activeCategory, setActiveCategory] = useState<FoodCategory | 'all'>('all');
  const [query, setQuery] = useState('');
  const [mealType, setMealType] = useState<MealType>('lunch');
  const [servingsById, setServingsById] = useState<Record<string, number>>({});
  const [recentlyAddedId, setRecentlyAddedId] = useState<string | null>(null);

  // Custom entry state
  const [customName, setCustomName] = useState('');
  const [customServing, setCustomServing] = useState('1 serving');
  const [customCalories, setCustomCalories] = useState('');
  const [customProtein, setCustomProtein] = useState('');
  const [customCarbs, setCustomCarbs] = useState('');
  const [customFat, setCustomFat] = useState('');
  const [saveCustomToCatalog, setSaveCustomToCatalog] = useState(true);
  const [customError, setCustomError] = useState<string | null>(null);
  const [customSuccess, setCustomSuccess] = useState<string | null>(null);

  const filteredItems = useMemo(() => {
    if (activeCategory === 'custom') return [];
    return filterFoodCatalog(catalog, activeCategory, query);
  }, [catalog, activeCategory, query]);

  const getServings = (id: string) => servingsById[id] ?? 1;

  const setServings = (id: string, value: number) => {
    setServingsById((prev) => ({ ...prev, [id]: value }));
  };

  const handleQuickAdd = (item: FoodItem) => {
    const qty = getServings(item.id);
    onAddCatalogFood(item, mealType, qty);
    setRecentlyAddedId(item.id);
    window.setTimeout(() => {
      setRecentlyAddedId((current) => (current === item.id ? null : current));
    }, 1200);
  };

  const handleCustomSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setCustomError(null);
    setCustomSuccess(null);

    const trimmedName = customName.trim();
    const cal = Number(customCalories);
    const pro = customProtein.trim() === '' ? 0 : Number(customProtein);
    const carbs = customCarbs.trim() === '' ? 0 : Number(customCarbs);
    const fat = customFat.trim() === '' ? 0 : Number(customFat);

    if (!trimmedName) {
      setCustomError('Please enter a food name.');
      return;
    }
    if (!Number.isFinite(cal) || cal < 0 || customCalories.trim() === '') {
      setCustomError('Please enter a valid calorie amount (0 or greater).');
      return;
    }
    if (!Number.isFinite(pro) || pro < 0 || !Number.isFinite(carbs) || carbs < 0 || !Number.isFinite(fat) || fat < 0) {
      setCustomError('Protein, carbs, and fat must be valid non-negative numbers.');
      return;
    }

    onAddCustomFood({
      name: trimmedName,
      servingLabel: customServing.trim() || '1 serving',
      calories: Math.round(cal),
      protein: Math.round(pro * 10) / 10,
      carbs: Math.round(carbs * 10) / 10,
      fat: Math.round(fat * 10) / 10,
      mealType,
      servings: 1,
      saveToCatalog: saveCustomToCatalog,
    });

    setCustomName('');
    setCustomCalories('');
    setCustomProtein('');
    setCustomCarbs('');
    setCustomFat('');
    setCustomSuccess(`Added "${trimmedName}" to ${MEAL_LABELS[mealType]}.`);
  };

  return (
    <section aria-label="Add calories and food items" className="space-y-5">
      {/* Top Row: Meal Selector + Search */}
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-3">
        {/* Meal Slot Segmented Control */}
        <div className="flex items-center gap-2 min-w-0">
          <span className="text-xs font-medium text-[var(--fl-text-muted)] whitespace-nowrap shrink-0">
            Log to:
          </span>
          <div
            className="inline-flex flex-1 sm:flex-initial p-1 rounded-lg bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] overflow-x-auto"
            role="radiogroup"
            aria-label="Meal slot"
          >
            {MEAL_OPTIONS.map((m) => {
              const selected = mealType === m;
              return (
                <button
                  key={m}
                  type="button"
                  role="radio"
                  aria-checked={selected}
                  onClick={() => setMealType(m)}
                  className={`flex-1 sm:flex-initial px-2.5 sm:px-3 py-1.5 text-xs font-medium rounded-md transition-colors whitespace-nowrap shrink-0 min-h-[36px] ${
                    selected
                      ? 'bg-[var(--fl-accent)] text-[var(--fl-on-accent)]'
                      : 'text-[var(--fl-text-secondary)] hover:text-[var(--fl-text-primary)]'
                  }`}
                >
                  {MEAL_LABELS[m]}
                </button>
              );
            })}
          </div>
        </div>

        {/* Search Input */}
        {activeCategory !== 'custom' && (
          <div className="relative flex-1 md:max-w-sm">
            <label htmlFor="food-search-input" className="sr-only">
              Search South Indian foods, KFC, Coca-Cola, Pepsi
            </label>
            <Search
              className="w-4 h-4 text-[var(--fl-text-muted)] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
              aria-hidden="true"
            />
            <input
              id="food-search-input"
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search Masala Dosa, KFC, Coca-Cola, Pepsi..."
              className="w-full pl-10 pr-3.5 py-2.5 text-sm rounded-xl bg-[var(--fl-surface-subtle)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] placeholder:text-[var(--fl-text-muted)] min-h-[44px]"
            />
          </div>
        )}
      </div>

      {/* Category Filter Tabs */}
      <div
        className="flex items-center gap-1.5 overflow-x-auto pb-1"
        role="tablist"
        aria-label="Food category filter"
      >
        {CATEGORY_TABS.map((tab) => {
          const active = activeCategory === tab.id;
          return (
            <button
              key={tab.id}
              type="button"
              role="tab"
              aria-selected={active}
              onClick={() => setActiveCategory(tab.id)}
              className={`px-3.5 py-2 text-xs font-semibold rounded-lg border transition-colors whitespace-nowrap shrink-0 min-h-[40px] ${
                active
                  ? 'bg-[var(--fl-accent-tonal)] border-[var(--fl-accent-border)] text-[var(--fl-accent)]'
                  : 'bg-[var(--fl-surface)] border-[var(--fl-border)] text-[var(--fl-text-secondary)] hover:bg-[var(--fl-surface-muted)]'
              }`}
            >
              {tab.label}
            </button>
          );
        })}
      </div>

      {/* Catalog List OR Custom Food Form */}
      {activeCategory === 'custom' ? (
        <form
          onSubmit={handleCustomSubmit}
          noValidate
          className="rounded-xl bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] p-5 space-y-4"
        >
          <div>
            <h3 className="text-base font-semibold text-[var(--fl-text-primary)]">
              Add Custom Food
            </h3>
            <p className="text-xs text-[var(--fl-text-secondary)] mt-0.5">
              Log any home-cooked meal or packaged item with exact calories and protein.
            </p>
          </div>

          {customError && (
            <div
              role="alert"
              className="px-3.5 py-2.5 rounded-lg text-xs font-medium border border-[var(--fl-danger)] text-[var(--fl-danger)] bg-[var(--fl-danger-tonal)]"
            >
              {customError}
            </div>
          )}

          {customSuccess && (
            <div
              role="status"
              className="px-3.5 py-2.5 rounded-lg text-xs font-medium border border-[var(--fl-accent-border)] text-[var(--fl-accent)] bg-[var(--fl-accent-tonal)]"
            >
              {customSuccess}
            </div>
          )}

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label
                htmlFor="custom-food-name"
                className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
              >
                Food Name *
              </label>
              <input
                id="custom-food-name"
                type="text"
                value={customName}
                onChange={(e) => setCustomName(e.target.value)}
                placeholder="e.g., Homemade Prawn Curry"
                className="w-full px-3.5 py-2.5 text-sm rounded-lg bg-[var(--fl-surface)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
              />
            </div>

            <div>
              <label
                htmlFor="custom-food-serving"
                className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
              >
                Serving Description
              </label>
              <input
                id="custom-food-serving"
                type="text"
                value={customServing}
                onChange={(e) => setCustomServing(e.target.value)}
                placeholder="e.g., 1 bowl (200g)"
                className="w-full px-3.5 py-2.5 text-sm rounded-lg bg-[var(--fl-surface)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
            <div>
              <label
                htmlFor="custom-food-calories"
                className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
              >
                Calories (kcal) *
              </label>
              <input
                id="custom-food-calories"
                type="number"
                min={0}
                step={1}
                value={customCalories}
                onChange={(e) => setCustomCalories(e.target.value)}
                placeholder="350"
                className="w-full px-3 py-2.5 text-sm font-num rounded-lg bg-[var(--fl-surface)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
              />
            </div>
            <div>
              <label
                htmlFor="custom-food-protein"
                className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
              >
                Protein (g)
              </label>
              <input
                id="custom-food-protein"
                type="number"
                min={0}
                step={0.5}
                value={customProtein}
                onChange={(e) => setCustomProtein(e.target.value)}
                placeholder="22"
                className="w-full px-3 py-2.5 text-sm font-num rounded-lg bg-[var(--fl-surface)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
              />
            </div>
            <div>
              <label
                htmlFor="custom-food-carbs"
                className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
              >
                Carbs (g)
              </label>
              <input
                id="custom-food-carbs"
                type="number"
                min={0}
                step={0.5}
                value={customCarbs}
                onChange={(e) => setCustomCarbs(e.target.value)}
                placeholder="18"
                className="w-full px-3 py-2.5 text-sm font-num rounded-lg bg-[var(--fl-surface)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
              />
            </div>
            <div>
              <label
                htmlFor="custom-food-fat"
                className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
              >
                Fat (g)
              </label>
              <input
                id="custom-food-fat"
                type="number"
                min={0}
                step={0.5}
                value={customFat}
                onChange={(e) => setCustomFat(e.target.value)}
                placeholder="12"
                className="w-full px-3 py-2.5 text-sm font-num rounded-lg bg-[var(--fl-surface)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
              />
            </div>
          </div>

          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pt-2">
            <label className="inline-flex items-center gap-2 text-xs text-[var(--fl-text-secondary)] cursor-pointer">
              <input
                type="checkbox"
                checked={saveCustomToCatalog}
                onChange={(e) => setSaveCustomToCatalog(e.target.checked)}
                className="w-4 h-4 accent-[var(--fl-accent)]"
              />
              Save to quick-add food list for future days
            </label>

            <button
              type="submit"
              className="inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl text-sm font-semibold bg-[var(--fl-accent)] text-[var(--fl-on-accent)] hover:bg-[var(--fl-accent-hover)] transition-colors whitespace-nowrap min-h-[44px]"
            >
              <Plus className="w-4 h-4" aria-hidden="true" />
              Add Custom Food
            </button>
          </div>
        </form>
      ) : (
        <div className="border-t border-[var(--fl-border)]">
          <div className="flex items-center justify-between py-2.5 text-xs text-[var(--fl-text-muted)]">
            <span>
              {filteredItems.length} {filteredItems.length === 1 ? 'item' : 'items'} available
            </span>
            <span className="hidden sm:inline">Select serving size and tap Add</span>
          </div>

          {filteredItems.length === 0 ? (
            <div className="py-10 text-center space-y-3">
              <p className="text-sm text-[var(--fl-text-secondary)]">
                No foods matched "{query}".
              </p>
              <button
                type="button"
                onClick={() => {
                  setCustomName(query);
                  setActiveCategory('custom');
                }}
                className="px-4 py-2 text-xs font-semibold rounded-lg bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)] border border-[var(--fl-accent-border)] min-h-[40px]"
              >
                Create "{query || 'Custom'}" as a Custom Entry
              </button>
            </div>
          ) : (
            <ul className="divide-y divide-[var(--fl-border)] max-h-[380px] overflow-y-auto overflow-x-hidden">
              {filteredItems.map((item) => {
                const qty = getServings(item.id);
                const scaledCal = Math.round(item.calories * qty);
                const scaledPro = Math.round(item.protein * qty * 10) / 10;
                const justAdded = recentlyAddedId === item.id;

                return (
                  <li
                    key={item.id}
                    className="py-3 flex flex-col sm:flex-row sm:items-center justify-between gap-2.5 sm:gap-3 hover:bg-[var(--fl-surface-subtle)] px-1 sm:px-2 rounded-lg transition-colors"
                  >
                    <div className="min-w-0 flex-1 flex items-start justify-between gap-2 sm:block">
                      <div className="min-w-0 flex-1">
                        <div className="text-sm font-semibold text-[var(--fl-text-primary)] truncate">
                          {item.name}
                        </div>
                        <div className="text-xs text-[var(--fl-text-muted)] mt-0.5 flex flex-wrap items-center gap-x-1.5 gap-y-0.5">
                          <span>{CATEGORY_LABELS[item.category]}</span>
                          <span aria-hidden="true">·</span>
                          <span>{item.servingLabel}</span>
                          <span aria-hidden="true" className="hidden sm:inline">·</span>
                          <span className="font-num text-[var(--fl-text-secondary)] hidden sm:inline">
                            C {Math.round(item.carbs * qty)}g · F {Math.round(item.fat * qty)}g
                          </span>
                        </div>
                      </div>

                      {/* Mobile inline kcal + protein readout next to title so bottom action bar never clips */}
                      <div className="text-right shrink-0 sm:hidden">
                        <div className="font-num text-xs font-semibold text-[var(--fl-text-primary)] whitespace-nowrap">
                          {scaledCal} kcal
                        </div>
                        <div className="font-num text-[11px] text-[var(--fl-protein)] whitespace-nowrap">
                          {scaledPro}g P
                        </div>
                      </div>
                    </div>

                    <div className="flex items-center justify-between sm:justify-end gap-2 sm:gap-3 shrink-0 w-full sm:w-auto">
                      {/* Serving Multiplier Buttons */}
                      <div
                        className="inline-flex items-center rounded-lg border border-[var(--fl-border)] bg-[var(--fl-surface)] p-0.5 shrink-0"
                        role="group"
                        aria-label={`Serving multiplier for ${item.name}`}
                      >
                        {SERVING_PRESETS.map((preset) => (
                          <button
                            key={preset}
                            type="button"
                            onClick={() => setServings(item.id, preset)}
                            className={`px-2 py-1 text-[11px] font-num font-medium rounded-md transition-colors min-h-[32px] whitespace-nowrap ${
                              qty === preset
                                ? 'bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)] font-semibold'
                                : 'text-[var(--fl-text-muted)] hover:text-[var(--fl-text-primary)]'
                            }`}
                          >
                            {preset}×
                          </button>
                        ))}
                      </div>

                      {/* Desktop Scaled Calories & Protein */}
                      <div className="hidden sm:block text-right min-w-[74px]">
                        <div className="font-num text-sm font-semibold text-[var(--fl-text-primary)] whitespace-nowrap">
                          {scaledCal} kcal
                        </div>
                        <div className="font-num text-xs text-[var(--fl-protein)] whitespace-nowrap">
                          {scaledPro}g P
                        </div>
                      </div>

                      {/* Add Button */}
                      <button
                        type="button"
                        onClick={() => handleQuickAdd(item)}
                        aria-label={`Add ${item.name} (${qty} serving${qty === 1 ? '' : 's'}) to ${MEAL_LABELS[mealType]}`}
                        className="inline-flex items-center justify-center gap-1 px-3.5 py-2 rounded-lg text-xs font-semibold transition-colors whitespace-nowrap shrink-0 min-h-[40px] min-w-[74px]"
                        style={{
                          backgroundColor: justAdded
                            ? 'var(--fl-success)'
                            : 'var(--fl-accent)',
                          color: justAdded ? '#FFFFFF' : 'var(--fl-on-accent)',
                        }}
                      >
                        {justAdded ? (
                          <>
                            <Check className="w-3.5 h-3.5" aria-hidden="true" />
                            Added
                          </>
                        ) : (
                          <>
                            <Plus className="w-3.5 h-3.5" aria-hidden="true" />
                            Add
                          </>
                        )}
                      </button>
                    </div>
                  </li>
                );
              })}
            </ul>
          )}
        </div>
      )}
    </section>
  );
};
