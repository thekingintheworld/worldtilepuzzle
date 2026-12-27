---
name: "Khmer Word Mahjong Admin"
description: "Warm, neutral Khmer-cultural desktop admin design system with Angkor red, temple gold, parchment cream, and Kantumruy Pro typography."
---

## Overview

The **Khmer Word Mahjong Admin** design system adapts the warm, culturally rooted aesthetic of *Khmer Word Mahjong* (ល្បែងផ្គុំពាក្យខ្មែរ) into a clean, neutral, high-clarity desktop web workspace (1440 × 900). While the mobile game features rich tactile Mahjong tile stacks and dense ornamental framing, the admin portal uses a restrained, breathable editorial layout: warm parchment cream backgrounds, crisp white elevated cards, deep Angkor red primary actions, and subtle temple-gold *kbach* (traditional Khmer ornament) accents that never compete with Khmer script legibility.

The target audience is game administrators and Khmer language educators managing vocabulary words, level configurations, and player accounts. Every surface prioritizes crisp contrast for complex stacked Khmer glyphs (such as ស្អ and ប្រ) alongside clean English administrative labels.

## Colors

The palette preserves the exact brand colors of *Khmer Word Mahjong* while pairing them with accessible neutral surface and text tones for data-heavy admin workflows.

- **Primary (`#8B1E1E` / Deep Angkor Red):** Reserved for primary calls to action (`Log in`, `Add word`, `Save`), active sidebar indicators, and brand identity. Paired with parchment cream (`#F8F1E3`) text.
- **Accent (`#C9A227` / Temple Gold):** Used sparingly for *kbach* border hairlines, focus highlights, secondary button outlines, and achievement/star indicators. Never used as body text on light backgrounds; use `accent-text` (`#755B00`) for readable gold-toned labels.
- **Surfaces:** Warm parchment cream (`#F8F1E3`) forms the outer canvas, while pure white (`#FFFFFF`) cards create clear elevation for forms, tables, and auth panels.
- **Semantic States:** Jade green (`#2E7D5B`) indicates success/active status; soft red (`#C0392B`) indicates errors and destructive actions; muted grey (`#9E9488`) indicates disabled controls.

```yaml
colors:
  deep-angkor-red: "#8B1E1E"
  temple-gold: "#C9A227"
  parchment-cream: "#F8F1E3"
  dark-brown: "#3B2A1A"
  jade-green: "#2E7D5B"
  soft-red: "#C0392B"
  muted-grey: "#9E9488"
  primary: "#8B1E1E"
  on-primary: "#F8F1E3"
  primary-hover: "#680109"
  primary-container: "#FFEDEB"
  on-primary-container: "#410003"
  accent: "#C9A227"
  accent-tint: "#FFEFCE"
  accent-text: "#755B00"
  surface: "#F8F1E3"
  surface-card: "#FFFFFF"
  surface-subtle: "#FBEFE1"
  on-surface: "#3B2A1A"
  on-surface-muted: "#655D53"
  outline: "#D0C5B8"
  outline-variant: "#EDE1D3"
  success: "#2E7D5B"
  on-success: "#FFFFFF"
  success-container: "#E6F4ED"
  on-success-container: "#003824"
  error: "#C0392B"
  on-error: "#FFFFFF"
  error-container: "#FFEDEA"
  on-error-container: "#8E130C"
  muted: "#9E9488"
  on-muted: "#2E2E2E"
```

## Typography

**Kantumruy Pro** is used across all headline, body, and label roles for both Khmer and Latin scripts. Its balanced proportions and open counters keep stacked Khmer consonants and subscripts legible at all administrative sizes.

```yaml
typography:
  display-lg:
    fontFamily: "Kantumruy Pro"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Kantumruy Pro"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Kantumruy Pro"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Kantumruy Pro"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 30px
    letterSpacing: 0px
  headline-sm:
    fontFamily: "Kantumruy Pro"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Kantumruy Pro"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Kantumruy Pro"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Kantumruy Pro"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Kantumruy Pro"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Kantumruy Pro"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Kantumruy Pro"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.25px
  label-sm:
    fontFamily: "Kantumruy Pro"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.25px
```

## Layout & Spacing

Designed primarily for **desktop web (1440 × 900)** with a clean, structured 8px spacing scale (4px half-step for micro-adjustments). Authenticated admin views use a persistent left sidebar (240px) and a top bar (64px) framing a scrollable parchment workspace. Standalone authentication pages (Admin Login) center a focused single card (`max-w-md`, 440px–460px wide) on the parchment canvas with subtle temple/kbach atmospheric framing.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 48px
  page-margin: 32px
```

## Elevation & Depth

Hierarchy is established primarily through **tonal surface contrast** (pure white `#FFFFFF` cards resting on warm parchment `#F8F1E3`) paired with crisp `1px` `outline-variant` (`#EDE1D3`) or subtle temple-gold (`#C9A227` at low opacity) borders. Cards use a soft, warm ambient shadow (`0 8px 28px -6px rgba(59, 42, 26, 0.08)`) so they feel tactile and grounded without heavy drop shadows or glassmorphism blur.

## Shapes

Corners are softly rounded to echo the carved ivory Mahjong tiles of the game while maintaining crisp administrative precision. Inputs and buttons use `8px` (`DEFAULT`) or `12px` (`md`), cards use `16px` (`lg`), and status chips/pills use `full`.

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions are crisp, restrained, and purposeful. Hover and focus transitions on buttons and inputs respond within `120ms`, while state alerts (such as login error banners) enter smoothly without jarring layout shifts.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Clear, direct, and respectful. Administrative labels are concise English with Khmer script included where it clarifies game identity or vocabulary content.
- **Capitalisation:** Sentence case for helper text, alerts, and table cells; title case for page titles (`Admin Login`, `Dashboard`) and sidebar navigation (`Dashboard`, `Words`, `Levels`, `Users`, `Log out`).
- **Button and action labels:** Action-oriented verbs (`Log in`, `Add word`, `Save level`).
- **Error states:** Plain-spoken and immediate, e.g., `"You do not have admin access"` for unauthorized login attempts, paired with an error icon and clear visual contrast.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Alert** → `@components/alert.html` — `alert-info`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
