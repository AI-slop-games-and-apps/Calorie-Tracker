import React, { useMemo, useState } from 'react';
import { Calendar, ChevronLeft, ChevronRight, ArrowUpRight } from 'lucide-react';
import type { FoodEntry, UserGoals } from '../types/nutrition';
import {
  aggregateEntries,
  buildMonthCalendar,
  computeEntryNutrition,
  computeRingMetrics,
  formatMonthTitle,
  formatReadableDate,
  getEntriesForDate,
  MEAL_LABELS,
  parseDateKey,
} from '../utils/nutrition';
import { DualRingGauge } from './DualRingGauge';

interface HistoryCalendarProps {
  entries: FoodEntry[];
  goals: UserGoals;
  todayKey: string;
  selectedDateKey: string;
  onSelectDate: (dateKey: string) => void;
  onOpenDateInHome: (dateKey: string) => void;
}

const WEEKDAYS = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

export const HistoryCalendar: React.FC<HistoryCalendarProps> = ({
  entries,
  goals,
  todayKey,
  selectedDateKey,
  onSelectDate,
  onOpenDateInHome,
}) => {
  const initialDate = parseDateKey(selectedDateKey);
  const [viewYear, setViewYear] = useState(initialDate.getFullYear());
  const [viewMonth, setViewMonth] = useState(initialDate.getMonth());

  const { cells, summary } = useMemo(
    () => buildMonthCalendar(viewYear, viewMonth, entries, goals, todayKey),
    [viewYear, viewMonth, entries, goals, todayKey]
  );

  const selectedDayEntries = useMemo(
    () => getEntriesForDate(entries, selectedDateKey),
    [entries, selectedDateKey]
  );
  const selectedDayTotals = useMemo(
    () => aggregateEntries(selectedDayEntries),
    [selectedDayEntries]
  );
  const selectedDayRings = useMemo(
    () => computeRingMetrics(selectedDayTotals, goals),
    [selectedDayTotals, goals]
  );

  const goPrevMonth = () => {
    if (viewMonth === 0) {
      setViewYear((y) => y - 1);
      setViewMonth(11);
    } else {
      setViewMonth((m) => m - 1);
    }
  };

  const goNextMonth = () => {
    if (viewMonth === 11) {
      setViewYear((y) => y + 1);
      setViewMonth(0);
    } else {
      setViewMonth((m) => m + 1);
    }
  };

  const jumpToCurrentMonth = () => {
    const today = parseDateKey(todayKey);
    setViewYear(today.getFullYear());
    setViewMonth(today.getMonth());
    onSelectDate(todayKey);
  };

  const todayParsed = parseDateKey(todayKey);
  const isViewingCurrentMonth =
    viewYear === todayParsed.getFullYear() && viewMonth === todayParsed.getMonth();

  return (
    <div className="space-y-6">
      {/* Month Summary KPI Strip (4 columns full width, single elevation) */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
        <div className="rounded-2xl bg-[var(--fl-surface)] border border-[var(--fl-border)] px-4 py-3.5">
          <div className="text-xs text-[var(--fl-text-muted)]">Days Logged</div>
          <div className="font-num text-xl font-semibold text-[var(--fl-text-primary)] mt-1">
            {summary.daysLogged}
          </div>
        </div>
        <div className="rounded-2xl bg-[var(--fl-surface)] border border-[var(--fl-border)] px-4 py-3.5">
          <div className="text-xs text-[var(--fl-text-muted)]">Avg Daily Calories</div>
          <div className="font-num text-xl font-semibold text-[var(--fl-text-primary)] mt-1">
            {summary.avgCalories.toLocaleString()}
            <span className="text-xs font-normal text-[var(--fl-text-muted)] ml-1">kcal</span>
          </div>
        </div>
        <div className="rounded-2xl bg-[var(--fl-surface)] border border-[var(--fl-border)] px-4 py-3.5">
          <div className="text-xs text-[var(--fl-text-muted)]">Avg Daily Protein</div>
          <div className="font-num text-xl font-semibold text-[var(--fl-protein)] mt-1">
            {summary.avgProtein}
            <span className="text-xs font-normal text-[var(--fl-text-muted)] ml-1">g</span>
          </div>
        </div>
        <div className="rounded-2xl bg-[var(--fl-surface)] border border-[var(--fl-border)] px-4 py-3.5">
          <div className="text-xs text-[var(--fl-text-muted)]">Protein Target Hit</div>
          <div className="font-num text-xl font-semibold text-[var(--fl-text-primary)] mt-1">
            {summary.proteinGoalHitDays}
            <span className="text-xs font-normal text-[var(--fl-text-muted)] ml-1">
              / {summary.daysLogged} days
            </span>
          </div>
        </div>
      </div>

      {/* Main Split: Monthly Calendar Grid + Selected Day Breakdown */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
        {/* Calendar Card */}
        <section
          aria-label="Monthly calorie and protein calendar"
          data-testid="history-calendar"
          className="xl:col-span-8 rounded-2xl bg-[var(--fl-surface)] border border-[var(--fl-border)] px-2.5 py-4 sm:p-6"
        >
          {/* Calendar Header */}
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pb-4 px-1.5 sm:px-0 border-b border-[var(--fl-border)]">
            <div className="flex items-center gap-2">
              <button
                type="button"
                onClick={goPrevMonth}
                aria-label="Previous month"
                className="w-10 h-10 inline-flex items-center justify-center rounded-xl border border-[var(--fl-border)] bg-[var(--fl-surface-subtle)] hover:bg-[var(--fl-surface-muted)] text-[var(--fl-text-primary)] transition-colors"
              >
                <ChevronLeft className="w-4 h-4" aria-hidden="true" />
              </button>
              <h2 className="text-base sm:text-lg font-semibold text-[var(--fl-text-primary)] min-w-[168px] text-center">
                {formatMonthTitle(viewYear, viewMonth)}
              </h2>
              <button
                type="button"
                onClick={goNextMonth}
                aria-label="Next month"
                className="w-10 h-10 inline-flex items-center justify-center rounded-xl border border-[var(--fl-border)] bg-[var(--fl-surface-subtle)] hover:bg-[var(--fl-surface-muted)] text-[var(--fl-text-primary)] transition-colors"
              >
                <ChevronRight className="w-4 h-4" aria-hidden="true" />
              </button>
              {!isViewingCurrentMonth && (
                <button
                  type="button"
                  onClick={jumpToCurrentMonth}
                  className="ml-1 px-3 py-2 text-xs font-semibold rounded-lg bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)] border border-[var(--fl-accent-border)] min-h-[38px] whitespace-nowrap"
                >
                  Today
                </button>
              )}
            </div>

            {/* Ring Max Reference Legend */}
            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-[var(--fl-text-secondary)]">
              <span className="inline-flex items-center gap-1.5">
                <span
                  className="w-2.5 h-1.5 rounded-full inline-block"
                  style={{ backgroundColor: 'var(--fl-accent)' }}
                  aria-hidden="true"
                />
                Calorie max {goals.calorieGoal.toLocaleString()}
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span
                  className="w-2.5 h-1.5 rounded-full inline-block"
                  style={{ backgroundColor: 'var(--fl-protein)' }}
                  aria-hidden="true"
                />
                Protein max {goals.proteinGoal}g
              </span>
            </div>
          </div>

          {/* Weekday Column Headers */}
          <div className="grid grid-cols-7 gap-x-0.5 sm:gap-2 mt-4 mb-2">
            {WEEKDAYS.map((day) => (
              <div
                key={day}
                className="text-center text-xs font-medium text-[var(--fl-text-muted)] py-1"
              >
                {day}
              </div>
            ))}
          </div>

          {/* 7-Column Calendar Cells: Borderless Circle Graph with Date at the Bottom */}
          <div className="grid grid-cols-7 gap-x-0.5 gap-y-2.5 sm:gap-2">
            {cells.map((cell) => {
              const isSelected = cell.dateKey === selectedDateKey;
              return (
                <button
                  key={cell.dateKey}
                  type="button"
                  onClick={() => onSelectDate(cell.dateKey)}
                  aria-pressed={isSelected}
                  aria-label={`${cell.dateKey}: ${cell.totals.calories} of ${goals.calorieGoal} kcal, ${cell.totals.protein} of ${goals.proteinGoal}g protein`}
                  className={`group flex flex-col items-center justify-start gap-1 py-0.5 px-0 transition-opacity focus-visible:outline-none ${
                    cell.inCurrentMonth
                      ? 'opacity-100'
                      : 'opacity-35 hover:opacity-70'
                  }`}
                >
                  {/* Circle Graph (Calories Outer + Protein Inner) */}
                  <div
                    className={`w-full max-w-[52px] sm:max-w-[64px] aspect-square flex items-center justify-center p-0.5 sm:p-1 rounded-full transition-colors ${
                      isSelected
                        ? 'bg-[var(--fl-accent-tonal)]'
                        : 'group-hover:bg-[var(--fl-surface-subtle)]'
                    }`}
                  >
                    <DualRingGauge
                      totals={cell.totals}
                      goals={goals}
                      rings={cell.rings}
                      size="sm"
                      compactLabel
                    />
                  </div>

                  {/* Date anchored cleanly at the bottom */}
                  <div className="w-full flex items-center justify-center">
                    <span
                      className={`font-num text-[11px] sm:text-xs leading-none min-w-[22px] px-1.5 py-0.5 rounded-full text-center transition-colors ${
                        cell.isToday
                          ? 'bg-[var(--fl-accent)] text-[var(--fl-on-accent)] font-semibold'
                          : isSelected
                            ? 'bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)] ring-1 ring-[var(--fl-accent)] font-semibold'
                            : 'text-[var(--fl-text-secondary)] font-medium'
                      }`}
                    >
                      {cell.dayNumber}
                    </span>
                  </div>
                </button>
              );
            })}
          </div>
        </section>

        {/* Selected Day Inspector */}
        <aside
          aria-label="Selected day details"
          data-testid="history-day-detail"
          className="xl:col-span-4 rounded-2xl bg-[var(--fl-surface)] border border-[var(--fl-border)] p-5 space-y-5"
        >
          <div className="flex items-start justify-between gap-3">
            <div>
              <div className="text-xs text-[var(--fl-text-muted)]">Selected Day</div>
              <h3 className="text-base font-semibold text-[var(--fl-text-primary)] mt-0.5">
                {formatReadableDate(selectedDateKey, todayKey)}
              </h3>
              <div className="font-num text-xs text-[var(--fl-text-muted)] mt-0.5">
                {selectedDateKey}
              </div>
            </div>
            <button
              type="button"
              onClick={() => onOpenDateInHome(selectedDateKey)}
              className="inline-flex items-center gap-1 px-3 py-2 text-xs font-semibold rounded-lg bg-[var(--fl-accent)] text-[var(--fl-on-accent)] hover:bg-[var(--fl-accent-hover)] transition-colors whitespace-nowrap shrink-0 min-h-[40px]"
            >
              Log / Edit
              <ArrowUpRight className="w-3.5 h-3.5" aria-hidden="true" />
            </button>
          </div>

          {/* Ring Summary */}
          <div className="flex items-center gap-4 py-3 border-y border-[var(--fl-border)]">
            <DualRingGauge
              totals={selectedDayTotals}
              goals={goals}
              rings={selectedDayRings}
              size="md"
            />
            <div className="flex-1 space-y-2.5 text-xs">
              <div>
                <div className="text-[var(--fl-text-muted)]">Calories</div>
                <div className="font-num text-sm font-semibold text-[var(--fl-text-primary)]">
                  {selectedDayTotals.calories.toLocaleString()} / {goals.calorieGoal.toLocaleString()} kcal
                </div>
                <div
                  className="text-[11px] font-medium"
                  style={{
                    color: selectedDayRings.isOverCalories
                      ? 'var(--fl-danger)'
                      : 'var(--fl-accent)',
                  }}
                >
                  {selectedDayRings.isOverCalories
                    ? `${Math.abs(selectedDayRings.caloriesRemaining)} kcal over`
                    : `${selectedDayRings.caloriesRemaining} kcal remaining`}
                </div>
              </div>
              <div>
                <div className="text-[var(--fl-text-muted)]">Protein</div>
                <div className="font-num text-sm font-semibold text-[var(--fl-protein)]">
                  {selectedDayTotals.protein}g / {goals.proteinGoal}g
                </div>
                <div className="text-[11px] text-[var(--fl-text-secondary)]">
                  {selectedDayRings.proteinPercent}% of daily requirement
                </div>
              </div>
            </div>
          </div>

          {/* Foods Eaten on Selected Day */}
          <div>
            <h4 className="text-xs font-semibold text-[var(--fl-text-secondary)] mb-2.5">
              Items Eaten ({selectedDayEntries.length})
            </h4>

            {selectedDayEntries.length === 0 ? (
              <div className="py-6 text-center space-y-2">
                <Calendar
                  className="w-6 h-6 text-[var(--fl-text-muted)] mx-auto opacity-60"
                  aria-hidden="true"
                />
                <p className="text-xs text-[var(--fl-text-muted)]">
                  No meals recorded on this date.
                </p>
              </div>
            ) : (
              <ul className="divide-y divide-[var(--fl-border)] max-h-[300px] overflow-y-auto pr-1">
                {selectedDayEntries.map((entry) => {
                  const n = computeEntryNutrition(entry);
                  return (
                    <li
                      key={entry.id}
                      className="py-2.5 flex items-center justify-between gap-2"
                    >
                      <div className="min-w-0">
                        <div className="text-xs font-semibold text-[var(--fl-text-primary)] truncate">
                          {entry.name}
                        </div>
                        <div className="text-[11px] text-[var(--fl-text-muted)]">
                          {MEAL_LABELS[entry.mealType]} · {entry.servings}×
                        </div>
                      </div>
                      <div className="text-right shrink-0">
                        <div className="font-num text-xs font-semibold text-[var(--fl-text-primary)]">
                          {n.calories} kcal
                        </div>
                        <div className="font-num text-[11px] text-[var(--fl-protein)]">
                          {n.protein}g P
                        </div>
                      </div>
                    </li>
                  );
                })}
              </ul>
            )}
          </div>
        </aside>
      </div>
    </div>
  );
};
