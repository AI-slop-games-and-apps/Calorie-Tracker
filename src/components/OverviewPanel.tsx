import React from 'react';
import { SlidersHorizontal } from 'lucide-react';
import type { FoodEntry, MealType, UserGoals } from '../types/nutrition';
import type { DailyTotals, RingMetrics } from '../utils/nutrition';
import { aggregateEntries, groupEntriesByMeal, MEAL_LABELS } from '../utils/nutrition';
import { DualRingGauge } from './DualRingGauge';

interface OverviewPanelProps {
  totals: DailyTotals;
  goals: UserGoals;
  rings: RingMetrics;
  dayEntries: FoodEntry[];
  onOpenGoals: () => void;
  onSwitchToAdd: () => void;
}

const MEAL_ORDER: MealType[] = ['breakfast', 'lunch', 'dinner', 'snack'];

export const OverviewPanel: React.FC<OverviewPanelProps> = ({
  totals,
  goals,
  rings,
  dayEntries,
  onOpenGoals,
  onSwitchToAdd,
}) => {
  const grouped = groupEntriesByMeal(dayEntries);
  const carbsPct = Math.min(100, Math.round((totals.carbs / Math.max(1, goals.carbsGoal)) * 100));
  const fatPct = Math.min(100, Math.round((totals.fat / Math.max(1, goals.fatGoal)) * 100));

  return (
    <section aria-label="Daily nutrition overview" className="space-y-6">
      {/* Main Hero Overview Grid: Dual Ring Anchor + Detailed Target Breakdown */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-center">
        {/* Left: Dominant Dual Ring Visualization */}
        <div className="lg:col-span-5 flex flex-col items-center justify-center py-2">
          <DualRingGauge totals={totals} goals={goals} rings={rings} size="lg" />

          {/* Clean Ring Legend (no pills, unboxed text with geometric swatch markers) */}
          <div className="mt-4 flex items-center justify-center gap-5 text-xs text-[var(--fl-text-secondary)]">
            <span className="inline-flex items-center gap-2">
              <span
                className="w-3 h-1.5 rounded-full inline-block"
                style={{
                  backgroundColor: rings.isOverCalories
                    ? 'var(--fl-danger)'
                    : 'var(--fl-accent)',
                }}
                aria-hidden="true"
              />
              Outer: Calories ({rings.caloriePercent}%)
            </span>
            <span className="inline-flex items-center gap-2">
              <span
                className="w-3 h-1.5 rounded-full inline-block"
                style={{ backgroundColor: 'var(--fl-protein)' }}
                aria-hidden="true"
              />
              Inner: Protein ({rings.proteinPercent}%)
            </span>
          </div>
        </div>

        {/* Right: Calorie & Protein Target Bars + Secondary Macros */}
        <div className="lg:col-span-7 space-y-5">
          <div className="flex items-start justify-between gap-4">
            <div>
              <h2 className="text-lg font-semibold text-[var(--fl-text-primary)]">
                Daily Progress
              </h2>
              <p className="text-sm text-[var(--fl-text-secondary)] mt-0.5">
                {rings.isOverCalories
                  ? `${Math.abs(rings.caloriesRemaining).toLocaleString()} kcal over your daily target`
                  : `${rings.caloriesRemaining.toLocaleString()} kcal remaining today`}
                {' · '}
                {rings.isProteinMet
                  ? 'Protein goal met'
                  : `${Math.ceil(rings.proteinRemaining)}g protein left`}
              </p>
            </div>
            <button
              type="button"
              onClick={onOpenGoals}
              className="inline-flex items-center gap-1.5 px-3 py-2 text-xs font-medium rounded-lg border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] bg-[var(--fl-surface-subtle)] hover:bg-[var(--fl-surface-muted)] transition-colors whitespace-nowrap shrink-0 min-h-[40px]"
            >
              <SlidersHorizontal className="w-3.5 h-3.5" aria-hidden="true" />
              Edit Goals
            </button>
          </div>

          {/* Primary Metrics: Calories & Protein */}
          <div className="space-y-4">
            {/* Calories */}
            <div>
              <div className="flex items-baseline justify-between text-sm mb-1.5">
                <span className="font-medium text-[var(--fl-text-primary)]">Calories</span>
                <div className="font-num text-sm">
                  <span className="font-semibold text-[var(--fl-text-primary)]">
                    {totals.calories.toLocaleString()}
                  </span>
                  <span className="text-[var(--fl-text-muted)]">
                    {' / '}
                    {goals.calorieGoal.toLocaleString()} kcal
                  </span>
                  <span
                    className="ml-2 text-xs font-medium"
                    style={{
                      color: rings.isOverCalories
                        ? 'var(--fl-danger)'
                        : 'var(--fl-accent)',
                    }}
                  >
                    {rings.isOverCalories ? `Over (${rings.caloriePercent}%)` : `${rings.caloriePercent}%`}
                  </span>
                </div>
              </div>
              <div className="h-2.5 w-full rounded-full overflow-hidden bg-[var(--fl-calorie-track)]">
                <div
                  className="h-full rounded-full transition-[width] duration-300 ease-out"
                  style={{
                    width: `${Math.min(100, rings.caloriePercent)}%`,
                    backgroundColor: rings.isOverCalories
                      ? 'var(--fl-danger)'
                      : 'var(--fl-accent)',
                  }}
                />
              </div>
            </div>

            {/* Protein */}
            <div>
              <div className="flex items-baseline justify-between text-sm mb-1.5">
                <span className="font-medium text-[var(--fl-text-primary)]">Protein</span>
                <div className="font-num text-sm">
                  <span className="font-semibold text-[var(--fl-text-primary)]">
                    {totals.protein}g
                  </span>
                  <span className="text-[var(--fl-text-muted)]">
                    {' / '}
                    {goals.proteinGoal}g
                  </span>
                  <span
                    className="ml-2 text-xs font-medium"
                    style={{ color: 'var(--fl-protein)' }}
                  >
                    {rings.isProteinMet ? `Met (${rings.proteinPercent}%)` : `${rings.proteinPercent}%`}
                  </span>
                </div>
              </div>
              <div className="h-2.5 w-full rounded-full overflow-hidden bg-[var(--fl-protein-track)]">
                <div
                  className="h-full rounded-full transition-[width] duration-300 ease-out"
                  style={{
                    width: `${Math.min(100, rings.proteinPercent)}%`,
                    backgroundColor: 'var(--fl-protein)',
                  }}
                />
              </div>
            </div>
          </div>

          {/* Secondary Macros: Carbs & Fat */}
          <div className="grid grid-cols-2 gap-4 pt-3 border-t border-[var(--fl-border)]">
            <div>
              <div className="flex items-baseline justify-between text-xs mb-1">
                <span className="text-[var(--fl-text-secondary)]">
                  <span className="sm:hidden">Carb</span>
                  <span className="hidden sm:inline">Carbohydrates</span>
                </span>
                <span className="font-num text-[var(--fl-text-primary)] font-medium">
                  {Math.round(totals.carbs)}g / {goals.carbsGoal}g
                </span>
              </div>
              <div className="h-1.5 w-full rounded-full bg-[var(--fl-surface-muted)] overflow-hidden">
                <div
                  className="h-full rounded-full bg-[var(--fl-text-secondary)] transition-[width] duration-300"
                  style={{ width: `${carbsPct}%` }}
                />
              </div>
            </div>
            <div>
              <div className="flex items-baseline justify-between text-xs mb-1">
                <span className="text-[var(--fl-text-secondary)]">Fat</span>
                <span className="font-num text-[var(--fl-text-primary)] font-medium">
                  {Math.round(totals.fat)}g / {goals.fatGoal}g
                </span>
              </div>
              <div className="h-1.5 w-full rounded-full bg-[var(--fl-surface-muted)] overflow-hidden">
                <div
                  className="h-full rounded-full bg-[var(--fl-text-muted)] transition-[width] duration-300"
                  style={{ width: `${fatPct}%` }}
                />
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Meal Slot Summary Strip (flat subtle row, zero nested cards) */}
      <div className="pt-5 border-t border-[var(--fl-border)]">
        <div className="flex items-center justify-between mb-3">
          <h3 className="text-sm font-semibold text-[var(--fl-text-primary)]">
            Breakdown by Meal
          </h3>
          <button
            type="button"
            onClick={onSwitchToAdd}
            className="text-xs font-semibold text-[var(--fl-accent)] hover:underline whitespace-nowrap"
          >
            + Add food to a meal
          </button>
        </div>
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
          {MEAL_ORDER.map((meal) => {
            const mealTotals = aggregateEntries(grouped[meal]);
            return (
              <div
                key={meal}
                className="rounded-xl px-3.5 py-2.5 bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)]"
              >
                <div className="text-xs text-[var(--fl-text-muted)]">
                  {MEAL_LABELS[meal]}
                </div>
                <div className="mt-1 flex items-baseline justify-between gap-2">
                  <span className="font-num text-sm font-semibold text-[var(--fl-text-primary)]">
                    {mealTotals.calories} kcal
                  </span>
                  <span className="font-num text-xs text-[var(--fl-protein)]">
                    {Math.round(mealTotals.protein)}g P
                  </span>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
};
