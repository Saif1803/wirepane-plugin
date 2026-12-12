---
name: theme
description: Use when Wirepane artboards should match this codebase's design tokens, a brand, a pasted design system or each other, such as "use our colors and fonts in Wirepane", "make these screens dark mode", or "sync the theme", or when a Wirepane theme should become CSS variables or Tailwind config in code.
argument-hint: "[artboards, or blank for all] [brand, design system or 'to code']"
allowed-tools: Read, Glob, Grep, mcp__wirepane, mcp__plugin_wirepane_wirepane
---

Bring this theme to the Wirepane canvas (or from it into code): $ARGUMENTS

A Wirepane theme is a light/dark `scheme` plus tokens. Every component on the artboard reads them, so one `set_theme` restyles a whole screen. Don't color components one by one to match a brand.

## Code → canvas

1. **Find the tokens.** Look in this order and stop at the first that has them: CSS variables in global CSS (`:root`, `.dark`), the Tailwind config or `@theme` block, a shadcn `components.json` plus its CSS, a theme file (`theme.ts`, `tokens.json`), then component styles.
2. **Map them** to Wirepane token names:

   | Codebase (shadcn and similar) | Wirepane token |
   |---|---|
   | `--background`, `--foreground` | `background`, `foreground` |
   | `--primary`, `--primary-foreground` | `primary`, `primary-foreground` |
   | `--muted`, `--muted-foreground` | `muted`, `muted-foreground` |
   | `--border`, `--input`, `--ring`, `--destructive` | same names |
   | `--card` | `surface` |
   | `--accent`, `--secondary` | `fill` (panels) |
   | `--radius` | `radius` |
   | body / heading / mono font | `font-sans`, `font-heading`, `font-mono` |

   Write each value as a CSS color. shadcn's bare `222 47% 11%` becomes `hsl(222 47% 11%)`; `oklch(…)` and hex pass as they are. Resolve `var(--x)` references to their values.
3. **Check the fonts** with `get_font_family_info`; for one that isn't available, use the closest suggestion and say so.
4. **Apply.** `set_theme` on one artboard with `tokens` (or paste a whole `:root { … }` block into `css`: names like `--primary` are recognized, but rename `--card` to `--surface` and drop variables with no Wirepane token). For dark mode: `scheme: "dark"` plus the `.dark` values. Then `set_theme` with `copyFrom` on every other artboard the user meant.
5. **Optional style guide.** If the user asks, add an artboard "Theme" showing swatches (cards with `fill` and the token name), the type scale (display to caption), and the components in each state (primary, secondary, ghost and destructive buttons; an input with a value and with a hint; a badge per status color).
6. `get_screenshot` one themed screen to confirm, then `focus_view` and `finish_working`.

## A brand or design system given in chat

Same steps from step 2: map what the user gave, fill the gaps with values that fit (a muted foreground about 55% between foreground and background, a border a step darker than the background), and name the values you chose.

## Canvas → code

1. `get_basic_info`: read the artboard's theme (scheme and tokens).
2. Write them in the project's own format: CSS variables under `:root` (and `.dark` for a dark scheme), the Tailwind theme, or the existing token file. Keep the project's existing names; add a new token only for a value the design introduces.
3. Load the fonts the way the project already loads fonts (`next/font`, a `<link>`, `@font-face`).
4. Don't edit the canvas. Call `finish_working` and list the files you changed.
