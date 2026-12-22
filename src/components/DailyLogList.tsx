import React, { useState } from 'react';
import { Minus, Plus, Trash2 } from 'lucide-react';
import type { FoodEntry, MealType } from '../types/nutrition';
import {
  CATEGORY_LABELS,
  computeEntryNutrition,
  MEAL_LABELS,
} from '../utils/nutrition';

interface DailyLogListProps {
  dateLabel: string;
  entries: FoodEntry[];
  totalCalories: number;
  totalProtein: number;
  onUpdateServings: (entryId: string, nextServings: number) => void;
  onDeleteEntry: (entryId: string) => void;
  onEmptyAction?: () => void;
  emptyActionLabel?: string;
}

const MEAL_FILTERS: Array<{ id: MealType | 'all'; label: string }> = [
  { id: 'all', label: 'All Meals' },
  { id: 'breakfast', label: 'Breakfast' },
  { id: 'lunch', label: 'Lunch' },
  { id: 'dinner', label: 'Dinner' },
  { id: 'snack', label: 'Snack' },
];

export const DailyLogList: React.FC<DailyLogListProps> = ({
  dateLabel,
  entries,
  totalCalories,
  totalProtein,
  onUpdateServings,
  onDeleteEntry,
  onEmptyAction,
  emptyActionLabel = 'Add food item',
}) => {
  const [mealFilter, setMealFilter] = useState<MealType | 'all'>('all');

  const visibleEntries =
    mealFilter === 'all'
      ? entries
      : entries.filter((entry) => entry.mealType === mealFilter);

  return (
    <section
      aria-label={`Foods eaten on ${dateLabel}`}
      data-testid="daily-food-log"
      className="rounded-2xl bg-[var(--fl-surface)] border border-[var(--fl-border)] p-4 sm:p-6"
    >
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pb-4 border-b border-[var(--fl-border)]">
        <div>
          <h2 className="text-base sm:text-lg font-semibold text-[var(--fl-text-primary)]">
            Eaten on {dateLabel}
          </h2>
          <p className="text-xs text-[var(--fl-text-muted)] mt-0.5 font-num">
            {entries.length} {entries.length === 1 ? 'item' : 'items'}
            {' · '}
            {totalCalories.toLocaleString()} kcal
            {' · '}
            {totalProtein}g protein
          </p>
        </div>

        {/* Meal filter segmented tabs */}
        {entries.length > 0 && (
          <div
            className="flex items-center justify-between sm:justify-start gap-0.5 sm:gap-1 w-full sm:w-auto"
            role="tablist"
            aria-label="Filter eaten items by meal"
          >
            {MEAL_FILTERS.map((f) => {
              const active = mealFilter === f.id;
              return (
                <button
                  key={f.id}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  onClick={() => setMealFilter(f.id)}
                  className={`flex-auto sm:flex-none px-1.5 sm:px-2.5 py-1.5 text-[11px] sm:text-xs font-medium rounded-lg transition-colors whitespace-nowrap text-center min-h-[34px] sm:min-h-[36px] ${
                    active
                      ? 'bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)] font-semibold'
                      : 'text-[var(--fl-text-muted)] hover:text-[var(--fl-text-primary)] hover:bg-[var(--fl-surface-muted)]'
                  }`}
                >
                  {f.id === 'all' ? (
                    <>
                      <span className="sm:hidden">All</span>
                      <span className="hidden sm:inline">{f.label}</span>
                    </>
                  ) : (
                    f.label
                  )}
                </button>
              );
            })}
          </div>
        )}
      </div>

      {/* Empty State */}
      {entries.length === 0 ? (
        <div className="py-10 text-center space-y-3">
          <p className="text-sm font-medium text-[var(--fl-text-primary)]">
            No food logged for {dateLabel} yet
          </p>
          <p className="text-xs text-[var(--fl-text-muted)] max-w-sm mx-auto">
            Add South Indian dishes, KFC meals, Coca-Cola, Pepsi, or a custom item to start tracking calories and protein.
          </p>
          {onEmptyAction && (
            <button
              type="button"
              onClick={onEmptyAction}
              className="mt-2 inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl text-xs font-semibold bg-[var(--fl-accent)] text-[var(--fl-on-accent)] hover:bg-[var(--fl-accent-hover)] transition-colors min-h-[44px]"
            >
              <Plus className="w-4 h-4" aria-hidden="true" />
              {emptyActionLabel}
            </button>
          )}
        </div>
      ) : visibleEntries.length === 0 ? (
        <div className="py-8 text-center">
          <p className="text-sm text-[var(--fl-text-secondary)]">
            No items logged under {MEAL_LABELS[mealFilter as MealType]}.
          </p>
        </div>
      ) : (
        <ul className="divide-y divide-[var(--fl-border)]">
          {visibleEntries.map((entry) => {
            const totals = computeEntryNutrition(entry);
            return (
              <li
                key={entry.id}
                className="py-3.5 flex flex-col sm:flex-row sm:items-center justify-between gap-3"
              >
                <div className="min-w-0 flex-1">
                  <div className="text-sm font-semibold text-[var(--fl-text-primary)] truncate">
                    {entry.name}
                  </div>
                  <div className="text-xs text-[var(--fl-text-muted)] mt-0.5 flex flex-wrap items-center gap-1.5">
                    <span>{MEAL_LABELS[entry.mealType]}</span>
                    <span aria-hidden="true">·</span>
                    <span>{CATEGORY_LABELS[entry.category]}</span>
                    <span aria-hidden="true">·</span>
                    <span>
                      {entry.servings}× {entry.servingLabel}
                    </span>
                  </div>
                </div>

                <div className="flex items-center justify-between sm:justify-end gap-3 shrink-0">
                  {/* Serving Adjuster */}
                  <div className="inline-flex items-center rounded-lg border border-[var(--fl-border)] bg-[var(--fl-surface-subtle)]">
                    <button
                      type="button"
                      onClick={() =>
                        entry.servings > 0.5
                          ? onUpdateServings(
                              entry.id,
                              Math.round((entry.servings - 0.5) * 10) / 10
                            )
                          : onDeleteEntry(entry.id)
                      }
                      aria-label={`Decrease servings of ${entry.name}`}
                      className="w-9 h-9 inline-flex items-center justify-center text-[var(--fl-text-secondary)] hover:text-[var(--fl-text-primary)] hover:bg-[var(--fl-surface-muted)] rounded-l-lg transition-colors"
                    >
                      <Minus className="w-3.5 h-3.5" aria-hidden="true" />
                    </button>
                    <span className="font-num text-xs font-semibold px-2 text-[var(--fl-text-primary)] min-w-[38px] text-center">
                      {entry.servings}×
                    </span>
                    <button
                      type="button"
                      onClick={() =>
                        onUpdateServings(
                          entry.id,
                          Math.round((entry.servings + 0.5) * 10) / 10
                        )
                      }
                      aria-label={`Increase servings of ${entry.name}`}
                      className="w-9 h-9 inline-flex items-center justify-center text-[var(--fl-text-secondary)] hover:text-[var(--fl-text-primary)] hover:bg-[var(--fl-surface-muted)] rounded-r-lg transition-colors"
                    >
                      <Plus className="w-3.5 h-3.5" aria-hidden="true" />
                    </button>
                  </div>

                  {/* Nutrition Readout */}
                  <div className="text-right min-w-[82px]">
                    <div className="font-num text-sm font-semibold text-[var(--fl-text-primary)]">
                      {totals.calories} kcal
                    </div>
                    <div className="font-num text-xs text-[var(--fl-protein)]">
                      {totals.protein}g P
                    </div>
                  </div>

                  {/* Delete Action */}
                  <button
                    type="button"
                    onClick={() => onDeleteEntry(entry.id)}
                    aria-label={`Remove ${entry.name} from log`}
                    className="w-10 h-10 inline-flex items-center justify-center rounded-lg text-[var(--fl-text-muted)] hover:text-[var(--fl-danger)] hover:bg-[var(--fl-danger-tonal)] transition-colors"
                  >
                    <Trash2 className="w-4 h-4" aria-hidden="true" />
                  </button>
                </div>
              </li>
            );
          })}
        </ul>
      )}
    </section>
  );
};
