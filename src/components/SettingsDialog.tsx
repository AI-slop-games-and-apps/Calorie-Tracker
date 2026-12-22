import React, { useState } from 'react';
import { Check, FlaskConical, FlaskConicalOff, Monitor, Moon, Sun, X } from 'lucide-react';
import type {
  AccentId,
  ActivityLevel,
  BiologicalSex,
  FitnessGoal,
  ThemeMode,
  UserGoals,
  UserProfile,
} from '../types/nutrition';
import { ACCENT_PALETTES, BUILT_IN_ACCENT_ORDER } from '../utils/theming';
import { calculateRecommendedGoals } from '../utils/nutrition';

export type SettingsTab = 'appearance' | 'goals' | 'demo' | 'about';

interface SettingsDialogProps {
  open: boolean;
  initialTab: SettingsTab;
  themeMode: ThemeMode;
  accentId: AccentId;
  effectiveDarkMode: boolean;
  goals: UserGoals;
  profile: UserProfile;
  demoMode: boolean;
  onClose: () => void;
  onChangeThemeMode: (mode: ThemeMode) => void;
  onChangeAccentId: (accent: AccentId) => void;
  onSaveGoalsAndProfile: (goals: UserGoals, profile: UserProfile) => void;
  onDisableDemo: () => void;
  onEnableDemo: () => void;
}

export const SettingsDialog: React.FC<SettingsDialogProps> = ({
  open,
  initialTab,
  themeMode,
  accentId,
  effectiveDarkMode,
  goals,
  profile,
  demoMode,
  onClose,
  onChangeThemeMode,
  onChangeAccentId,
  onSaveGoalsAndProfile,
  onDisableDemo,
  onEnableDemo,
}) => {
  const [activeTab, setActiveTab] = useState<SettingsTab>(initialTab);
  const [draftGoals, setDraftGoals] = useState<UserGoals>(goals);
  const [draftProfile, setDraftProfile] = useState<UserProfile>(profile);
  const [goalsMessage, setGoalsMessage] = useState<string | null>(null);
  const [goalsError, setGoalsError] = useState<string | null>(null);

  React.useEffect(() => {
    if (open) {
      setActiveTab(initialTab);
      setDraftGoals(goals);
      setDraftProfile(profile);
      setGoalsMessage(null);
      setGoalsError(null);
    }
  }, [open, initialTab, goals, profile]);

  if (!open) return null;

  const handleApplyRecommended = () => {
    const rec = calculateRecommendedGoals(draftProfile);
    setDraftGoals(rec);
    setGoalsError(null);
    setGoalsMessage(
      `Calculated ${rec.calorieGoal.toLocaleString()} kcal & ${rec.proteinGoal}g protein. Click Save Goals to apply.`
    );
  };

  const handleSaveGoals = (e: React.FormEvent) => {
    e.preventDefault();
    setGoalsError(null);
    setGoalsMessage(null);

    if (draftGoals.calorieGoal < 800 || draftGoals.calorieGoal > 8000) {
      setGoalsError('Daily calorie target must be between 800 and 8,000 kcal.');
      return;
    }
    if (draftGoals.proteinGoal < 20 || draftGoals.proteinGoal > 400) {
      setGoalsError('Daily protein target must be between 20g and 400g.');
      return;
    }

    onSaveGoalsAndProfile(draftGoals, draftProfile);
    setGoalsMessage('Daily calorie and protein goals saved.');
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-xs"
      role="dialog"
      aria-modal="true"
      aria-labelledby="settings-dialog-title"
      onClick={onClose}
    >
      <div
        className="w-full max-w-xl max-h-[88vh] flex flex-col rounded-2xl bg-[var(--fl-surface)] border border-[var(--fl-border-strong)] shadow-2xl overflow-hidden"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Dialog Header */}
        <div className="flex items-center justify-between px-5 py-4 border-b border-[var(--fl-border)]">
          <h2
            id="settings-dialog-title"
            className="text-base font-semibold text-[var(--fl-text-primary)]"
          >
            Settings
          </h2>
          <button
            type="button"
            onClick={onClose}
            aria-label="Close settings"
            className="w-10 h-10 inline-flex items-center justify-center rounded-xl text-[var(--fl-text-muted)] hover:text-[var(--fl-text-primary)] hover:bg-[var(--fl-surface-muted)] transition-colors"
          >
            <X className="w-4 h-4" aria-hidden="true" />
          </button>
        </div>

        {/* Settings Navigation Tabs */}
        <div
          className="flex items-center gap-1 px-5 pt-3 border-b border-[var(--fl-border)]"
          role="tablist"
          aria-label="Settings sections"
        >
          {(
            [
              { id: 'appearance', label: 'Appearance' },
              { id: 'goals', label: 'Daily Goals' },
              { id: 'demo', label: 'Demo Data' },
              { id: 'about', label: 'About' },
            ] as const
          ).map((tab) => {
            const selected = activeTab === tab.id;
            return (
              <button
                key={tab.id}
                type="button"
                role="tab"
                aria-selected={selected}
                onClick={() => setActiveTab(tab.id)}
                className={`px-2.5 sm:px-3.5 py-2.5 text-xs font-semibold border-b-2 transition-colors whitespace-nowrap -mb-px ${
                  selected
                    ? 'border-[var(--fl-accent)] text-[var(--fl-accent)]'
                    : 'border-transparent text-[var(--fl-text-muted)] hover:text-[var(--fl-text-primary)]'
                }`}
              >
                {tab.label}
              </button>
            );
          })}
        </div>

        {/* Scrollable Dialog Body */}
        <div className="p-5 overflow-y-auto space-y-6">
          {activeTab === 'appearance' && (
            <div className="space-y-6">
              {/* Theme Mode 3-Way Control (System / Light / Dark) */}
              <div>
                <h3 className="text-sm font-semibold text-[var(--fl-text-primary)]">
                  Theme
                </h3>
                <p className="text-xs text-[var(--fl-text-muted)] mt-0.5">
                  Controls light or dark appearance independently from your chosen accent color.
                </p>

                <div
                  className="grid grid-cols-3 gap-2 mt-3"
                  role="radiogroup"
                  aria-label="Theme mode"
                >
                  {(
                    [
                      { id: 'system', label: 'System', Icon: Monitor },
                      { id: 'light', label: 'Light', Icon: Sun },
                      { id: 'dark', label: 'Dark', Icon: Moon },
                    ] as const
                  ).map(({ id, label, Icon }) => {
                    const selected = themeMode === id;
                    return (
                      <button
                        key={id}
                        type="button"
                        role="radio"
                        aria-checked={selected}
                        onClick={() => onChangeThemeMode(id)}
                        className={`flex items-center justify-center gap-2 py-2.5 px-3 rounded-xl border text-xs font-semibold transition-colors min-h-[44px] ${
                          selected
                            ? 'bg-[var(--fl-accent-tonal)] border-[var(--fl-accent)] text-[var(--fl-accent)]'
                            : 'bg-[var(--fl-surface-subtle)] border-[var(--fl-border)] text-[var(--fl-text-secondary)] hover:bg-[var(--fl-surface-muted)]'
                        }`}
                      >
                        <Icon className="w-4 h-4" aria-hidden="true" />
                        {label}
                      </button>
                    );
                  })}
                </div>
              </div>

              {/* Accent Color: System Accent + 2x2 Built-in Palettes */}
              <div>
                <h3 className="text-sm font-semibold text-[var(--fl-text-primary)]">
                  Accent Color
                </h3>
                <p className="text-xs text-[var(--fl-text-muted)] mt-0.5">
                  Tints surfaces, hairline borders, and progress rings across light and dark modes.
                </p>

                <div
                  className="space-y-2.5 mt-3"
                  role="radiogroup"
                  aria-label="Accent color palette"
                >
                  {/* System Accent Option */}
                  <button
                    type="button"
                    role="radio"
                    aria-checked={accentId === 'system'}
                    onClick={() => onChangeAccentId('system')}
                    className={`w-full flex items-center justify-between px-3.5 py-3 rounded-xl border text-left transition-colors min-h-[48px] ${
                      accentId === 'system'
                        ? 'bg-[var(--fl-accent-tonal)] border-[var(--fl-accent)]'
                        : 'bg-[var(--fl-surface-subtle)] border-[var(--fl-border)] hover:bg-[var(--fl-surface-muted)]'
                    }`}
                  >
                    <div className="flex items-center gap-3">
                      <span
                        className="w-5 h-5 rounded-full border border-[var(--fl-border-strong)]"
                        style={{
                          background:
                            'conic-gradient(from 0deg, #2563EB, #0F766E, #147A39, #4F46E5, #2563EB)',
                        }}
                        aria-hidden="true"
                      />
                      <div>
                        <div className="text-xs font-semibold text-[var(--fl-text-primary)]">
                          System accent
                        </div>
                        <div className="text-[11px] text-[var(--fl-text-muted)]">
                          Tracks your OS accent color with automatic 4.5:1 contrast adjustment
                        </div>
                      </div>
                    </div>
                    {accentId === 'system' && (
                      <Check
                        className="w-4 h-4 text-[var(--fl-accent)] shrink-0"
                        aria-hidden="true"
                      />
                    )}
                  </button>

                  {/* 2x2 Palette Grid */}
                  <div className="grid grid-cols-2 gap-2.5">
                    {BUILT_IN_ACCENT_ORDER.map((id) => {
                      const palette = ACCENT_PALETTES[id];
                      const selected = accentId === id;
                      const swatch = effectiveDarkMode
                        ? palette.swatchDark
                        : palette.swatchLight;
                      return (
                        <button
                          key={id}
                          type="button"
                          role="radio"
                          aria-checked={selected}
                          onClick={() => onChangeAccentId(id)}
                          className={`flex items-center justify-between px-3.5 py-3 rounded-xl border text-left transition-colors min-h-[48px] ${
                            selected
                              ? 'bg-[var(--fl-accent-tonal)] border-[var(--fl-accent)]'
                              : 'bg-[var(--fl-surface-subtle)] border-[var(--fl-border)] hover:bg-[var(--fl-surface-muted)]'
                          }`}
                        >
                          <span className="flex items-center gap-2.5">
                            <span
                              className="w-5 h-5 rounded-full shrink-0"
                              style={{ backgroundColor: swatch }}
                              aria-hidden="true"
                            />
                            <span className="text-xs font-semibold text-[var(--fl-text-primary)]">
                              {palette.label}
                            </span>
                          </span>
                          {selected && (
                            <Check
                              className="w-4 h-4 text-[var(--fl-accent)] shrink-0"
                              aria-hidden="true"
                            />
                          )}
                        </button>
                      );
                    })}
                  </div>
                </div>
              </div>
            </div>
          )}

          {activeTab === 'goals' && (
            <form onSubmit={handleSaveGoals} className="space-y-5">
              <div>
                <h3 className="text-sm font-semibold text-[var(--fl-text-primary)]">
                  Required Daily Calorie &amp; Protein Goals
                </h3>
                <p className="text-xs text-[var(--fl-text-muted)] mt-0.5">
                  These max values scale the circular progress rings on Home and the monthly History calendar.
                </p>
              </div>

              {goalsError && (
                <div
                  role="alert"
                  className="px-3.5 py-2.5 rounded-lg text-xs font-medium border border-[var(--fl-danger)] text-[var(--fl-danger)] bg-[var(--fl-danger-tonal)]"
                >
                  {goalsError}
                </div>
              )}

              {goalsMessage && (
                <div
                  role="status"
                  className="px-3.5 py-2.5 rounded-lg text-xs font-medium border border-[var(--fl-accent-border)] text-[var(--fl-accent)] bg-[var(--fl-accent-tonal)]"
                >
                  {goalsMessage}
                </div>
              )}

              {/* Direct Target Inputs */}
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label
                    htmlFor="goal-calories-input"
                    className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
                  >
                    Daily Calories (kcal)
                  </label>
                  <input
                    id="goal-calories-input"
                    type="number"
                    min={800}
                    max={8000}
                    step={10}
                    value={draftGoals.calorieGoal}
                    onChange={(e) =>
                      setDraftGoals((g) => ({
                        ...g,
                        calorieGoal: Number(e.target.value) || 0,
                      }))
                    }
                    className="w-full px-3.5 py-2.5 text-sm font-num rounded-xl bg-[var(--fl-surface-subtle)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
                  />
                </div>
                <div>
                  <label
                    htmlFor="goal-protein-input"
                    className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
                  >
                    Daily Protein (g)
                  </label>
                  <input
                    id="goal-protein-input"
                    type="number"
                    min={20}
                    max={400}
                    step={1}
                    value={draftGoals.proteinGoal}
                    onChange={(e) =>
                      setDraftGoals((g) => ({
                        ...g,
                        proteinGoal: Number(e.target.value) || 0,
                      }))
                    }
                    className="w-full px-3.5 py-2.5 text-sm font-num rounded-xl bg-[var(--fl-surface-subtle)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
                  />
                </div>
                <div>
                  <label
                    htmlFor="goal-carbs-input"
                    className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
                  >
                    Daily Carbs (g)
                  </label>
                  <input
                    id="goal-carbs-input"
                    type="number"
                    min={20}
                    max={800}
                    step={5}
                    value={draftGoals.carbsGoal}
                    onChange={(e) =>
                      setDraftGoals((g) => ({
                        ...g,
                        carbsGoal: Number(e.target.value) || 0,
                      }))
                    }
                    className="w-full px-3.5 py-2.5 text-sm font-num rounded-xl bg-[var(--fl-surface-subtle)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
                  />
                </div>
                <div>
                  <label
                    htmlFor="goal-fat-input"
                    className="block text-xs font-medium text-[var(--fl-text-secondary)] mb-1.5"
                  >
                    Daily Fat (g)
                  </label>
                  <input
                    id="goal-fat-input"
                    type="number"
                    min={15}
                    max={300}
                    step={1}
                    value={draftGoals.fatGoal}
                    onChange={(e) =>
                      setDraftGoals((g) => ({
                        ...g,
                        fatGoal: Number(e.target.value) || 0,
                      }))
                    }
                    className="w-full px-3.5 py-2.5 text-sm font-num rounded-xl bg-[var(--fl-surface-subtle)] border border-[var(--fl-border-strong)] text-[var(--fl-text-primary)] min-h-[44px]"
                  />
                </div>
              </div>

              {/* Personal Requirement Calculator */}
              <div className="pt-4 border-t border-[var(--fl-border)] space-y-3">
                <div className="flex items-center justify-between gap-2">
                  <h4 className="text-xs font-semibold text-[var(--fl-text-primary)]">
                    Personal Target Calculator
                  </h4>
                  <button
                    type="button"
                    onClick={handleApplyRecommended}
                    className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)] border border-[var(--fl-accent-border)] min-h-[36px]"
                  >
                    Calculate Recommended
                  </button>
                </div>

                <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">
                  <div>
                    <label
                      htmlFor="profile-age"
                      className="block text-[11px] text-[var(--fl-text-muted)] mb-1"
                    >
                      Age
                    </label>
                    <input
                      id="profile-age"
                      type="number"
                      min={13}
                      max={100}
                      value={draftProfile.age}
                      onChange={(e) =>
                        setDraftProfile((p) => ({ ...p, age: Number(e.target.value) || 25 }))
                      }
                      className="w-full px-3 py-2 text-xs font-num rounded-lg bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] text-[var(--fl-text-primary)] min-h-[40px]"
                    />
                  </div>
                  <div>
                    <label
                      htmlFor="profile-height"
                      className="block text-[11px] text-[var(--fl-text-muted)] mb-1"
                    >
                      Height (cm)
                    </label>
                    <input
                      id="profile-height"
                      type="number"
                      min={120}
                      max={230}
                      value={draftProfile.heightCm}
                      onChange={(e) =>
                        setDraftProfile((p) => ({
                          ...p,
                          heightCm: Number(e.target.value) || 170,
                        }))
                      }
                      className="w-full px-3 py-2 text-xs font-num rounded-lg bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] text-[var(--fl-text-primary)] min-h-[40px]"
                    />
                  </div>
                  <div>
                    <label
                      htmlFor="profile-weight"
                      className="block text-[11px] text-[var(--fl-text-muted)] mb-1"
                    >
                      Weight (kg)
                    </label>
                    <input
                      id="profile-weight"
                      type="number"
                      min={35}
                      max={220}
                      value={draftProfile.weightKg}
                      onChange={(e) =>
                        setDraftProfile((p) => ({
                          ...p,
                          weightKg: Number(e.target.value) || 70,
                        }))
                      }
                      className="w-full px-3 py-2 text-xs font-num rounded-lg bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] text-[var(--fl-text-primary)] min-h-[40px]"
                    />
                  </div>
                  <div>
                    <label
                      htmlFor="profile-sex"
                      className="block text-[11px] text-[var(--fl-text-muted)] mb-1"
                    >
                      Sex
                    </label>
                    <select
                      id="profile-sex"
                      value={draftProfile.sex}
                      onChange={(e) =>
                        setDraftProfile((p) => ({
                          ...p,
                          sex: e.target.value as BiologicalSex,
                        }))
                      }
                      className="w-full px-3 py-2 text-xs rounded-lg bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] text-[var(--fl-text-primary)] min-h-[40px]"
                    >
                      <option value="male">Male</option>
                      <option value="female">Female</option>
                    </select>
                  </div>
                  <div>
                    <label
                      htmlFor="profile-activity"
                      className="block text-[11px] text-[var(--fl-text-muted)] mb-1"
                    >
                      Activity
                    </label>
                    <select
                      id="profile-activity"
                      value={draftProfile.activityLevel}
                      onChange={(e) =>
                        setDraftProfile((p) => ({
                          ...p,
                          activityLevel: e.target.value as ActivityLevel,
                        }))
                      }
                      className="w-full px-3 py-2 text-xs rounded-lg bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] text-[var(--fl-text-primary)] min-h-[40px]"
                    >
                      <option value="sedentary">Sedentary</option>
                      <option value="light">Lightly active</option>
                      <option value="moderate">Moderately active</option>
                      <option value="active">Very active</option>
                    </select>
                  </div>
                  <div>
                    <label
                      htmlFor="profile-goal"
                      className="block text-[11px] text-[var(--fl-text-muted)] mb-1"
                    >
                      Goal
                    </label>
                    <select
                      id="profile-goal"
                      value={draftProfile.fitnessGoal}
                      onChange={(e) =>
                        setDraftProfile((p) => ({
                          ...p,
                          fitnessGoal: e.target.value as FitnessGoal,
                        }))
                      }
                      className="w-full px-3 py-2 text-xs rounded-lg bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] text-[var(--fl-text-primary)] min-h-[40px]"
                    >
                      <option value="lose">Lose weight</option>
                      <option value="maintain">Maintain weight</option>
                      <option value="gain">Build muscle</option>
                    </select>
                  </div>
                </div>
              </div>

              <div className="flex justify-end pt-2">
                <button
                  type="submit"
                  className="px-5 py-2.5 rounded-xl text-xs font-semibold bg-[var(--fl-accent)] text-[var(--fl-on-accent)] hover:bg-[var(--fl-accent-hover)] transition-colors min-h-[44px]"
                >
                  Save Goals
                </button>
              </div>
            </form>
          )}

          {activeTab === 'demo' && (
            <div className="space-y-4">
              <div>
                <h3 className="text-sm font-semibold text-[var(--fl-text-primary)]">
                  Demo Mode &amp; Sample Data
                </h3>
                <p className="text-xs text-[var(--fl-text-muted)] mt-0.5 leading-relaxed">
                  CalorieLink starts with a sample month of South Indian dishes, KFC meals, and drinks so you can preview the rings and history calendar. Adding your first meal automatically removes all demo entries and keeps this control in Settings.
                </p>
              </div>

              <div className="rounded-xl p-4 bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div className="space-y-1">
                  <div className="text-xs font-semibold text-[var(--fl-text-primary)]">
                    {demoMode ? 'Demo data is currently enabled' : 'Demo data is disabled'}
                  </div>
                  <p className="text-[11px] text-[var(--fl-text-muted)] leading-relaxed">
                    {demoMode
                      ? 'Disable demo mode to clear all sample meals and start with an empty log.'
                      : 'Re-enable sample month entries anytime to preview filled calorie and protein rings.'}
                  </p>
                </div>

                {demoMode ? (
                  <button
                    type="button"
                    onClick={onDisableDemo}
                    className="inline-flex items-center justify-center gap-1.5 px-4 py-2.5 rounded-xl text-xs font-semibold bg-[var(--fl-danger)] text-white hover:opacity-90 transition-opacity whitespace-nowrap shrink-0 min-h-[42px]"
                  >
                    <FlaskConicalOff className="w-3.5 h-3.5" aria-hidden="true" />
                    Disable Demo
                  </button>
                ) : (
                  <button
                    type="button"
                    onClick={onEnableDemo}
                    className="inline-flex items-center justify-center gap-1.5 px-4 py-2.5 rounded-xl text-xs font-semibold border border-[var(--fl-accent-border)] bg-[var(--fl-accent-tonal)] text-[var(--fl-accent)] hover:bg-[var(--fl-accent)] hover:text-[var(--fl-on-accent)] transition-colors whitespace-nowrap shrink-0 min-h-[42px]"
                  >
                    <FlaskConical className="w-3.5 h-3.5" aria-hidden="true" />
                    Enable Demo Data
                  </button>
                )}
              </div>
            </div>
          )}

          {activeTab === 'about' && (
            <div className="space-y-4">
              <div>
                <h3 className="text-sm font-semibold text-[var(--fl-text-primary)]">
                  CalorieLink
                </h3>
                <p className="text-xs text-[var(--fl-text-secondary)] mt-1 leading-relaxed">
                  A personal calorie and protein tracker built with South Indian dishes, fast food chains (including KFC), soft drinks (Coca-Cola, Pepsi), and a full-month circular progress calendar.
                </p>
              </div>

              <div className="rounded-xl p-4 bg-[var(--fl-surface-subtle)] border border-[var(--fl-border)] space-y-1.5 text-xs text-[var(--fl-text-secondary)]">
                <div className="font-semibold text-[var(--fl-text-primary)]">
                  Local-Only Privacy
                </div>
                <p>
                  All meal logs, custom foods, personal calorie/protein goals, and theme settings are stored locally in your browser.
                </p>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};
