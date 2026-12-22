import test from 'node:test';
import assert from 'node:assert/strict';
import {
  ACCENT_PALETTES,
  contrastRatio,
  deriveAccentRamp,
  migrateLegacyThemeFields,
  mixRgb,
  parseCssColorToRgb,
  resolveProteinToken,
} from './theming';

test('built-in light and dark accents meet >= 4.5:1 contrast on Canvas, Surface, and Surface Subtle', () => {
  const lightBases = [
    { base: { r: 246, g: 247, b: 249 }, tint: 0.04 },
    { base: { r: 255, g: 255, b: 255 }, tint: 0.025 },
    { base: { r: 248, g: 249, b: 250 }, tint: 0.045 },
  ];
  const darkBases = [
    { base: { r: 11, g: 15, b: 23 }, tint: 0.04 },
    { base: { r: 18, g: 23, b: 34 }, tint: 0.045 },
    { base: { r: 24, g: 31, b: 44 }, tint: 0.06 },
  ];

  for (const palette of Object.values(ACCENT_PALETTES)) {
    const lightRgb = parseCssColorToRgb(palette.light.accent)!;
    for (const s of lightBases) {
      const ratio = contrastRatio(lightRgb, mixRgb(s.base, lightRgb, s.tint));
      assert.ok(ratio >= 4.5, `${palette.id} light ratio ${ratio.toFixed(2)} < 4.5`);
    }

    const darkRgb = parseCssColorToRgb(palette.dark.accent)!;
    for (const s of darkBases) {
      const ratio = contrastRatio(darkRgb, mixRgb(s.base, darkRgb, s.tint));
      assert.ok(ratio >= 4.5, `${palette.id} dark ratio ${ratio.toFixed(2)} < 4.5`);
    }
  }
});

test('deriveAccentRamp adjusts reference system colors from THEMING.md to accessible contrast', () => {
  const vectors = ['#2563EB', '#FBC02D', '#E91E63', '#4CAF50'];

  for (const hex of vectors) {
    const lightRamp = deriveAccentRamp(hex, false);
    const darkRamp = deriveAccentRamp(hex, true);
    const lightRgb = parseCssColorToRgb(lightRamp.accent)!;
    const darkRgb = parseCssColorToRgb(darkRamp.accent)!;

    // Must meet >= 4.5:1 on light subtle surface and dark subtle surface
    const lightRatio = contrastRatio(
      lightRgb,
      mixRgb({ r: 248, g: 249, b: 250 }, lightRgb, 0.045)
    );
    const darkRatio = contrastRatio(
      darkRgb,
      mixRgb({ r: 24, g: 31, b: 44 }, darkRgb, 0.06)
    );
    assert.ok(lightRatio >= 4.5, `${hex} light derived ${lightRamp.accent} failed contrast`);
    assert.ok(darkRatio >= 4.5, `${hex} dark derived ${darkRamp.accent} failed contrast`);

    // On-accent text must be either pure white or #0B0F17
    assert.ok(lightRamp.onAccent === '#FFFFFF' || lightRamp.onAccent === '#0B0F17');
    assert.ok(darkRamp.onAccent === '#FFFFFF' || darkRamp.onAccent === '#0B0F17');
  }

  // Yellow #FBC02D must stay unchanged in dark mode and darken significantly in light mode
  assert.equal(deriveAccentRamp('#FBC02D', true).accent, '#FBC02D');
  assert.equal(deriveAccentRamp('#2563EB', false).accent, '#2563EB');
});

test('deriveAccentRamp falls back to cobalt on invalid or pure black input', () => {
  assert.equal(deriveAccentRamp('rgb(0, 0, 0)', false).accent, ACCENT_PALETTES.cobalt.light.accent);
  assert.equal(deriveAccentRamp('not-a-color', true).accent, ACCENT_PALETTES.cobalt.dark.accent);
});

test('migrateLegacyThemeFields converts legacy FitLink keys cleanly', () => {
  assert.deepEqual(migrateLegacyThemeFields({ useSystemPalette: true }), {
    themeMode: 'system',
    accentId: 'system',
  });
  assert.deepEqual(
    migrateLegacyThemeFields({ useSystemPalette: false, darkTheme: true, accentPalette: 'teal' }),
    { themeMode: 'dark', accentId: 'teal' }
  );
  assert.deepEqual(migrateLegacyThemeFields({ themeMode: 'light', accentId: 'sage' }), {
    themeMode: 'light',
    accentId: 'sage',
  });
});

test('resolveProteinToken uses contrasting amber for teal/sage and teal/emerald for cobalt/indigo', () => {
  assert.equal(resolveProteinToken('cobalt', false).color, '#0D9488');
  assert.equal(resolveProteinToken('teal', false).color, '#B45309');
  assert.equal(resolveProteinToken('sage', true).color, '#FBBF24');
  assert.equal(resolveProteinToken('indigo', true).color, '#34D399');
});
