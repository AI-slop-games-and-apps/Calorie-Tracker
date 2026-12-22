import { useEffect, useState } from 'react';
import type { AccentId, ThemeMode } from '../types/nutrition';
import { resolveActiveRamp, resolveProteinToken } from '../utils/theming';

function probeSystemAccentColor(): string | null {
  if (typeof document === 'undefined' || !document.body) return null;
  const probe = document.createElement('span');
  probe.style.color = 'AccentColor';
  probe.style.position = 'absolute';
  probe.style.visibility = 'hidden';
  probe.style.pointerEvents = 'none';
  document.body.appendChild(probe);
  const computed = window.getComputedStyle(probe).color;
  document.body.removeChild(probe);
  if (!computed || computed === 'rgb(0, 0, 0)' || computed === 'rgba(0, 0, 0, 0)') {
    return null;
  }
  return computed;
}

/**
 * Synchronizes FitLink themeMode ('system' | 'light' | 'dark') and accentId
 * onto document.documentElement data-theme and --fl-* CSS custom properties.
 */
export function useTheme(themeMode: ThemeMode, accentId: AccentId) {
  const [systemPrefersDark, setSystemPrefersDark] = useState<boolean>(() => {
    if (typeof window === 'undefined' || !window.matchMedia) return false;
    return window.matchMedia('(prefers-color-scheme: dark)').matches;
  });

  useEffect(() => {
    if (typeof window === 'undefined' || !window.matchMedia) return;
    const media = window.matchMedia('(prefers-color-scheme: dark)');
    const onChange = (event: MediaQueryListEvent) => setSystemPrefersDark(event.matches);
    media.addEventListener('change', onChange);
    return () => media.removeEventListener('change', onChange);
  }, []);

  const effectiveDarkMode =
    themeMode === 'dark' ? true : themeMode === 'light' ? false : systemPrefersDark;

  useEffect(() => {
    const root = document.documentElement;
    root.setAttribute('data-theme', effectiveDarkMode ? 'dark' : 'light');

    const systemAccent = accentId === 'system' ? probeSystemAccentColor() : null;
    const ramp = resolveActiveRamp(accentId, effectiveDarkMode, systemAccent);
    const protein = resolveProteinToken(accentId, effectiveDarkMode);

    root.style.setProperty('--fl-accent', ramp.accent);
    root.style.setProperty('--fl-accent-hover', ramp.hover);
    root.style.setProperty('--fl-accent-tonal', ramp.tonal);
    root.style.setProperty('--fl-accent-border', ramp.border);
    root.style.setProperty('--fl-on-accent', ramp.onAccent);
    root.style.setProperty('--fl-protein', protein.color);
    root.style.setProperty('--fl-protein-track', protein.track);
  }, [effectiveDarkMode, accentId]);

  return { effectiveDarkMode };
}
