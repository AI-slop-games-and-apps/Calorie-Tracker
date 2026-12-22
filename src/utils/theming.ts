import type { AccentId, BuiltInAccentId, ThemeMode } from '../types/nutrition';

export interface AccentRamp {
  accent: string;
  hover: string;
  tonal: string;
  border: string;
  onAccent: string;
}

export interface AccentPaletteDefinition {
  id: BuiltInAccentId;
  label: string;
  swatchLight: string;
  swatchDark: string;
  light: AccentRamp;
  dark: AccentRamp;
}

/**
 * Exact FitLink Built-in Accent Palettes from THEMING.md Section 1.
 */
export const ACCENT_PALETTES: Record<BuiltInAccentId, AccentPaletteDefinition> = {
  cobalt: {
    id: 'cobalt',
    label: 'Cobalt Blue',
    swatchLight: '#2563EB',
    swatchDark: '#60A5FA',
    light: {
      accent: '#2563EB',
      hover: '#1D4ED8',
      tonal: '#EFF6FF',
      border: '#BFDBFE',
      onAccent: '#FFFFFF',
    },
    dark: {
      accent: '#60A5FA',
      hover: '#93C5FD',
      tonal: 'rgba(37, 99, 235, 0.22)',
      border: 'rgba(96, 165, 250, 0.45)',
      onAccent: '#0B0F17',
    },
  },
  teal: {
    id: 'teal',
    label: 'Deep Teal',
    swatchLight: '#0F766E',
    swatchDark: '#2DD4BF',
    light: {
      accent: '#0F766E',
      hover: '#115E59',
      tonal: '#CCFBF1',
      border: '#99F6E4',
      onAccent: '#FFFFFF',
    },
    dark: {
      accent: '#2DD4BF',
      hover: '#5EEAD4',
      tonal: 'rgba(20, 184, 166, 0.22)',
      border: 'rgba(45, 212, 191, 0.45)',
      onAccent: '#0B0F17',
    },
  },
  sage: {
    id: 'sage',
    label: 'Pine Sage',
    swatchLight: '#147A39',
    swatchDark: '#4ADE80',
    light: {
      accent: '#147A39',
      hover: '#166534',
      tonal: '#DCFCE7',
      border: '#BBF7D0',
      onAccent: '#FFFFFF',
    },
    dark: {
      accent: '#4ADE80',
      hover: '#86EFAC',
      tonal: 'rgba(34, 197, 94, 0.22)',
      border: 'rgba(74, 222, 128, 0.45)',
      onAccent: '#0B0F17',
    },
  },
  indigo: {
    id: 'indigo',
    label: 'Slate Indigo',
    swatchLight: '#4F46E5',
    swatchDark: '#818CF8',
    light: {
      accent: '#4F46E5',
      hover: '#4338CA',
      tonal: '#EEF2FF',
      border: '#C7D2FE',
      onAccent: '#FFFFFF',
    },
    dark: {
      accent: '#818CF8',
      hover: '#A5B4FC',
      tonal: 'rgba(99, 102, 241, 0.22)',
      border: 'rgba(129, 140, 248, 0.45)',
      onAccent: '#0B0F17',
    },
  },
};

export const BUILT_IN_ACCENT_ORDER: BuiltInAccentId[] = [
  'cobalt',
  'teal',
  'sage',
  'indigo',
];

export interface Rgb {
  r: number;
  g: number;
  b: number;
}

export function parseCssColorToRgb(input: string): Rgb | null {
  const trimmed = input.trim();
  const hexMatch = /^#([0-9a-f]{6})$/i.exec(trimmed);
  if (hexMatch) {
    const int = parseInt(hexMatch[1], 16);
    return {
      r: (int >> 16) & 255,
      g: (int >> 8) & 255,
      b: int & 255,
    };
  }
  const rgbMatch = /^rgba?\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})/i.exec(trimmed);
  if (rgbMatch) {
    return {
      r: Math.min(255, Number(rgbMatch[1])),
      g: Math.min(255, Number(rgbMatch[2])),
      b: Math.min(255, Number(rgbMatch[3])),
    };
  }
  return null;
}

export function rgbToHex({ r, g, b }: Rgb): string {
  const toHex = (n: number) =>
    Math.max(0, Math.min(255, Math.round(n)))
      .toString(16)
      .padStart(2, '0')
      .toUpperCase();
  return `#${toHex(r)}${toHex(g)}${toHex(b)}`;
}

export function mixRgb(base: Rgb, overlay: Rgb, overlayWeight: number): Rgb {
  const w = Math.max(0, Math.min(1, overlayWeight));
  return {
    r: base.r * (1 - w) + overlay.r * w,
    g: base.g * (1 - w) + overlay.g * w,
    b: base.b * (1 - w) + overlay.b * w,
  };
}

export function rgbToHsl({ r, g, b }: Rgb): { h: number; s: number; l: number } {
  const rn = r / 255;
  const gn = g / 255;
  const bn = b / 255;
  const max = Math.max(rn, gn, bn);
  const min = Math.min(rn, gn, bn);
  const l = (max + min) / 2;
  let h = 0;
  let s = 0;

  if (max !== min) {
    const d = max - min;
    s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
    switch (max) {
      case rn:
        h = (gn - bn) / d + (gn < bn ? 6 : 0);
        break;
      case gn:
        h = (bn - rn) / d + 2;
        break;
      default:
        h = (rn - gn) / d + 4;
        break;
    }
    h *= 60;
  }

  return { h, s: s * 100, l: l * 100 };
}

export function hslToRgb(h: number, sPct: number, lPct: number): Rgb {
  const s = Math.max(0, Math.min(100, sPct)) / 100;
  const l = Math.max(0, Math.min(100, lPct)) / 100;
  const c = (1 - Math.abs(2 * l - 1)) * s;
  const x = c * (1 - Math.abs(((h / 60) % 2) - 1));
  const m = l - c / 2;

  let r1 = 0;
  let g1 = 0;
  let b1 = 0;
  const hh = ((h % 360) + 360) % 360;

  if (hh < 60) [r1, g1, b1] = [c, x, 0];
  else if (hh < 120) [r1, g1, b1] = [x, c, 0];
  else if (hh < 180) [r1, g1, b1] = [0, c, x];
  else if (hh < 240) [r1, g1, b1] = [0, x, c];
  else if (hh < 300) [r1, g1, b1] = [x, 0, c];
  else [r1, g1, b1] = [c, 0, x];

  return {
    r: Math.round((r1 + m) * 255),
    g: Math.round((g1 + m) * 255),
    b: Math.round((b1 + m) * 255),
  };
}

function relativeLuminance({ r, g, b }: Rgb): number {
  const linear = [r, g, b].map((v) => {
    const s = v / 255;
    return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
  });
  return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
}

export function contrastRatio(a: Rgb, b: Rgb): number {
  const la = relativeLuminance(a);
  const lb = relativeLuminance(b);
  const lighter = Math.max(la, lb);
  const darker = Math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

const LIGHT_SURFACES: Array<{ base: Rgb; tint: number }> = [
  { base: { r: 246, g: 247, b: 249 }, tint: 0.04 },  // Canvas #F6F7F9
  { base: { r: 255, g: 255, b: 255 }, tint: 0.025 }, // Surface #FFFFFF
  { base: { r: 248, g: 249, b: 250 }, tint: 0.045 }, // Surface Subtle #F8F9FA
];

const DARK_SURFACES: Array<{ base: Rgb; tint: number }> = [
  { base: { r: 11, g: 15, b: 23 }, tint: 0.04 },   // Canvas #0B0F17
  { base: { r: 18, g: 23, b: 34 }, tint: 0.045 },  // Surface #121722
  { base: { r: 24, g: 31, b: 44 }, tint: 0.06 },   // Surface Subtle #181F2C
];

const WHITE: Rgb = { r: 255, g: 255, b: 255 };
const BLACK: Rgb = { r: 0, g: 0, b: 0 };
const ON_DARK_ACCENT: Rgb = { r: 11, g: 15, b: 23 }; // #0B0F17

function passesAllSurfaces(candidate: Rgb, isDark: boolean): boolean {
  const surfaces = isDark ? DARK_SURFACES : LIGHT_SURFACES;
  return surfaces.every(({ base, tint }) => {
    const tinted = mixRgb(base, candidate, tint);
    return contrastRatio(candidate, tinted) >= 4.5;
  });
}

/**
 * Derives a contrast-safe System Accent Ramp per THEMING.md Section 2.
 * Falls back to Cobalt if the input is invalid or cannot meet 4.5:1 within L 10%-90%.
 */
export function deriveAccentRamp(baseColor: string, isDark: boolean): AccentRamp {
  const fallback = isDark ? ACCENT_PALETTES.cobalt.dark : ACCENT_PALETTES.cobalt.light;
  const parsed = parseCssColorToRgb(baseColor);
  if (!parsed) return fallback;

  // Reject pure black or heavily desaturated/extreme values per THEMING.md
  if (parsed.r === 0 && parsed.g === 0 && parsed.b === 0) return fallback;
  const hsl = rgbToHsl(parsed);
  if (hsl.s < 8) return fallback;

  let lightness = hsl.l;
  let candidate = parsed;

  while (!passesAllSurfaces(candidate, isDark)) {
    lightness = isDark ? lightness + 2 : lightness - 2;
    if (lightness < 10 || lightness > 90) {
      return fallback;
    }
    candidate = hslToRgb(hsl.h, hsl.s, lightness);
  }

  const accentHex = rgbToHex(candidate);
  const hoverRgb = isDark
    ? mixRgb(candidate, WHITE, 0.2)
    : mixRgb(candidate, BLACK, 0.15);

  const tonal = isDark
    ? `rgba(${Math.round(candidate.r)}, ${Math.round(candidate.g)}, ${Math.round(candidate.b)}, 0.22)`
    : rgbToHex(mixRgb(WHITE, candidate, 0.07));

  const border = isDark
    ? `rgba(${Math.round(candidate.r)}, ${Math.round(candidate.g)}, ${Math.round(candidate.b)}, 0.45)`
    : rgbToHex(mixRgb(WHITE, candidate, 0.25));

  const contrastWhite = contrastRatio(candidate, WHITE);
  const contrastDark = contrastRatio(candidate, ON_DARK_ACCENT);
  const onAccent = contrastWhite >= contrastDark ? '#FFFFFF' : '#0B0F17';

  return {
    accent: accentHex,
    hover: rgbToHex(hoverRgb),
    tonal,
    border,
    onAccent,
  };
}

export function resolveActiveRamp(
  accentId: AccentId,
  isDark: boolean,
  systemAccentColor: string | null
): AccentRamp {
  if (accentId === 'system') {
    if (systemAccentColor) {
      return deriveAccentRamp(systemAccentColor, isDark);
    }
    return isDark ? ACCENT_PALETTES.cobalt.dark : ACCENT_PALETTES.cobalt.light;
  }
  const palette = ACCENT_PALETTES[accentId] ?? ACCENT_PALETTES.cobalt;
  return isDark ? palette.dark : palette.light;
}

/**
 * Picks a high-contrast secondary color for the Protein ring so it never blends
 * into Teal or Sage calorie accents.
 */
export function resolveProteinToken(
  accentId: AccentId,
  isDark: boolean
): { color: string; track: string } {
  const isGreenOrTeal = accentId === 'teal' || accentId === 'sage';
  if (isGreenOrTeal) {
    return isDark
      ? { color: '#FBBF24', track: 'rgba(251, 191, 36, 0.18)' }
      : { color: '#B45309', track: 'rgba(180, 83, 9, 0.14)' };
  }
  return isDark
    ? { color: '#34D399', track: 'rgba(52, 211, 153, 0.18)' }
    : { color: '#0D9488', track: 'rgba(13, 148, 136, 0.14)' };
}

export function migrateLegacyThemeFields(raw: Record<string, unknown>): {
  themeMode: ThemeMode;
  accentId: AccentId;
} {
  if (
    raw.themeMode === 'system' ||
    raw.themeMode === 'light' ||
    raw.themeMode === 'dark'
  ) {
    const accentId =
      raw.accentId === 'system' ||
      raw.accentId === 'cobalt' ||
      raw.accentId === 'teal' ||
      raw.accentId === 'sage' ||
      raw.accentId === 'indigo'
        ? raw.accentId
        : 'cobalt';
    return { themeMode: raw.themeMode, accentId };
  }

  if (raw.useSystemPalette === true) {
    return { themeMode: 'system', accentId: 'system' };
  }

  const themeMode: ThemeMode = raw.darkTheme === true ? 'dark' : 'light';
  const legacyAccent = raw.accentPalette;
  const accentId: AccentId =
    legacyAccent === 'cobalt' ||
    legacyAccent === 'teal' ||
    legacyAccent === 'sage' ||
    legacyAccent === 'indigo'
      ? legacyAccent
      : 'cobalt';
  return { themeMode, accentId };
}
