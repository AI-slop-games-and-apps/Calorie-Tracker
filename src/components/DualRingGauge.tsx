import React from 'react';
import type { DailyTotals, RingMetrics } from '../utils/nutrition';
import type { UserGoals } from '../types/nutrition';

interface DualRingGaugeProps {
  totals: DailyTotals;
  goals: UserGoals;
  rings: RingMetrics;
  size?: 'sm' | 'md' | 'lg';
  compactLabel?: boolean;
}

function formatCompactCal(cal: number): string {
  if (cal <= 0) return '0';
  if (cal >= 1000) {
    return `${(cal / 1000).toFixed(1)}k`;
  }
  return String(cal);
}

export const DualRingGauge: React.FC<DualRingGaugeProps> = ({
  totals,
  goals,
  rings,
  size = 'lg',
  compactLabel = false,
}) => {
  const config =
    size === 'lg'
      ? { dim: 212, outerR: 92, innerR: 72, outerStroke: 13, innerStroke: 11 }
      : size === 'md'
        ? { dim: 136, outerR: 58, innerR: 44, outerStroke: 9, innerStroke: 8 }
        : { dim: 58, outerR: 25, innerR: 18, outerStroke: 4.5, innerStroke: 4 };

  const center = config.dim / 2;
  const outerCirc = 2 * Math.PI * config.outerR;
  const innerCirc = 2 * Math.PI * config.innerR;

  const outerOffset = outerCirc * (1 - rings.calorieRatio);
  const innerOffset = innerCirc * (1 - rings.proteinRatio);

  const calorieStrokeColor = rings.isOverCalories
    ? 'var(--fl-danger)'
    : 'var(--fl-accent)';

  const hasEntries = totals.entryCount > 0;

  const isSmall = size === 'sm';

  return (
    <div
      className={`relative inline-flex items-center justify-center shrink-0 ${
        isSmall ? 'w-full max-w-[48px] sm:max-w-[58px] aspect-square' : ''
      }`}
      style={isSmall ? undefined : { width: config.dim, height: config.dim }}
      role="img"
      aria-label={`Calories ${totals.calories} of ${goals.calorieGoal} kcal (${rings.caloriePercent}%), Protein ${totals.protein} of ${goals.proteinGoal} grams (${rings.proteinPercent}%)`}
    >
      <svg
        width={isSmall ? undefined : config.dim}
        height={isSmall ? undefined : config.dim}
        viewBox={`0 0 ${config.dim} ${config.dim}`}
        className={isSmall ? 'block w-full h-full' : 'block'}
      >
        {/* Outer Ring Track (Calories) */}
        <circle
          cx={center}
          cy={center}
          r={config.outerR}
          fill="none"
          stroke="var(--fl-calorie-track)"
          strokeWidth={config.outerStroke}
        />
        {/* Outer Ring Progress (Calories) */}
        {rings.calorieRatio > 0 && (
          <circle
            cx={center}
            cy={center}
            r={config.outerR}
            fill="none"
            stroke={calorieStrokeColor}
            strokeWidth={config.outerStroke}
            strokeLinecap="round"
            strokeDasharray={outerCirc}
            strokeDashoffset={outerOffset}
            transform={`rotate(-90 ${center} ${center})`}
            className="transition-[stroke-dashoffset] duration-300 ease-out"
          />
        )}

        {/* Inner Ring Track (Protein) */}
        <circle
          cx={center}
          cy={center}
          r={config.innerR}
          fill="none"
          stroke="var(--fl-protein-track)"
          strokeWidth={config.innerStroke}
        />
        {/* Inner Ring Progress (Protein) */}
        {rings.proteinRatio > 0 && (
          <circle
            cx={center}
            cy={center}
            r={config.innerR}
            fill="none"
            stroke="var(--fl-protein)"
            strokeWidth={config.innerStroke}
            strokeLinecap="round"
            strokeDasharray={innerCirc}
            strokeDashoffset={innerOffset}
            transform={`rotate(-90 ${center} ${center})`}
            className="transition-[stroke-dashoffset] duration-300 ease-out"
          />
        )}
      </svg>

      {/* Center Readout */}
      {size === 'lg' && (
        <div className="absolute inset-0 flex flex-col items-center justify-center text-center pointer-events-none px-4">
          <span className="font-num text-3xl font-semibold tracking-tight text-[var(--fl-text-primary)] leading-none">
            {totals.calories.toLocaleString()}
          </span>
          <span className="text-xs text-[var(--fl-text-muted)] mt-1.5 font-num">
            / {goals.calorieGoal.toLocaleString()} kcal
          </span>
          <div className="mt-2.5 pt-2 border-t border-[var(--fl-border)] flex items-center gap-1.5 text-xs">
            <span className="font-num font-semibold text-[var(--fl-protein)]">
              {Math.round(totals.protein)}g
            </span>
            <span className="text-[var(--fl-text-muted)] font-num">
              / {goals.proteinGoal}g P
            </span>
          </div>
        </div>
      )}

      {size === 'md' && (
        <div className="absolute inset-0 flex flex-col items-center justify-center text-center pointer-events-none px-2">
          <span className="font-num text-lg font-semibold text-[var(--fl-text-primary)] leading-none">
            {totals.calories.toLocaleString()}
          </span>
          <span className="text-[11px] text-[var(--fl-text-muted)] mt-0.5">kcal</span>
          <span className="font-num text-xs font-medium text-[var(--fl-protein)] mt-1">
            {Math.round(totals.protein)}g P
          </span>
        </div>
      )}

      {size === 'sm' && compactLabel && (
        <div className="absolute inset-0 flex flex-col items-center justify-center text-center pointer-events-none leading-none">
          {hasEntries ? (
            <>
              <span className="font-num text-[10px] font-semibold text-[var(--fl-text-primary)]">
                {formatCompactCal(totals.calories)}
              </span>
              <span className="font-num text-[9px] font-medium text-[var(--fl-protein)] mt-0.5">
                {Math.round(totals.protein)}g
              </span>
            </>
          ) : (
            <span className="text-[10px] text-[var(--fl-text-muted)] opacity-50">—</span>
          )}
        </div>
      )}
    </div>
  );
};
